extends "res://tests/f042_play.gd"
## The run round the pond (F041), with the real keys.   -s tests/f041_play.gd -- play [shots] [gentle] [end] [look] [stay]
## play: all three rounds, run with W and Shift. end: from the fountain on. look: only pictures of everybody, every time round.
## stay: he stands still when he should run.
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
	r.last_a=r.turn_of(r.cam.position)
	r.turn_=u

func run_to(u:float,stop:Callable,limit:=60.):
	hold(KEY_W,true)
	hold(KEY_SHIFT,true)
	var from:float=r.t
	while alive() and r.turn_<u and not stop.call() and r.t-from<limit:
		var q:Vector3=r.way(r.turn_+.035,-.1 if absf(fposmod(r.turn_,1.)-fposmod(r.its_turn,1.))<.08 else 0.)
		face(q+Vector3(0,1.5,0),.15)
		await process_frame
	hold(KEY_W,false)
	hold(KEY_SHIFT,false)
	check(r.t-from<limit,"it takes him %.1f s to %.2f"%[r.t-from,u])

func pictures():
	args.append("shots")
	await until(func():return r.t>5.2,20,"the title")
	for l in 3:
		at_turn(l+.30)
		await wait(.4)
		for q in [["gate",.01,0.,.10,0.,1.4],["reader",r.READER-.022,.2,r.READER,1.6,1.15],["feeder",r.FEEDER-.022,.2,r.FEEDER,1.6,1.15],["neck",r.NAPE-.012,-.7,r.NAPE,-1.3,1.45]]:
			at_turn(l+q[1],q[2])
			face(r.way(q[3],q[4])+Vector3(0,q[5],0),1.)
			await wait(.35)
			await shot("%d%s"%[l+1,q[0]])
		# as near as one can get
		var n:Vector3=r.looker.p.global_position
		put(n+(r.out_(r.NAPE)*.62)+Vector3(0,1.62,0),n+Vector3(0,1.44,0))
		await wait(.2)
		await shot("%dneck_near"%(l+1))
		for f in [["feeder",r.feeder,r.FEEDER],["reader",r.reader,r.READER]]:
			var h:Vector3=f[1].p.head()
			put(h-r.out_(f[2])*.75+Vector3(0,.12,0),h-Vector3(0,.10,0))
			await wait(.2)
			await shot("%d%s_near"%[l+1,f[0]])
		at_turn(l+.40)
		r.its_turn=l+.40+1.9/78.
		r.its_pace=.3
		await wait(.2)
		face(r.it.head(),1.)
		await process_frame
		await shot("%drunner"%(l+1))
		put(r.it.head()+r.it.global_basis.z*.62,r.it.head()-Vector3(0,.05,0))
		await process_frame
		await process_frame
		await shot("%drunner_near"%(l+1))
	print("PASS pictures ",n_shot)
	quit(0)

func play():
	while r.t<1.2:await process_frame
	await shot("in")
	var rounds:float=r.t
	if not args.has("end"):
		for u in [.5,1.1,1.6,2.1,2.28]:
			await run_to(u,func():return false)
			await shot("run%03d"%int(u*100))
			if gentle_() and u>2.:break
	print("ROUNDS ",snappedf(r.t-rounds,.1)," s")
	if gentle_():
		await run_to(2.985,func():return r.phase=="home" and r._near(r.latch(),1.2,.2))
		put(r.latch()*Vector3(1,0,1)+Vector3(0,r.eye,.75),r.latch())
		await press("Open the gate")
	else:
		at_turn(2.+r.FOUNTAIN-.010,.35)
		await wait(5.)                         # what he would have been shown on the way
		at_turn(2.+r.FOUNTAIN-.010,.35)
		face(r.spout,1.)
		await wait(.3)
		print("AT ",r.turn_," ",r.cam.position.distance_to(r.spout)," ",r.phase," ",r.job.size()," ",r.scare," ",r.exiting," [",r.offered,"] ",(r.spout-r.cam.position).normalized().dot(-r.cam.global_basis.z)," spout ",r.spout," cam ",r.cam.position)
		await press("Wash your hands")
		await until(func():return r.phase=="hand",9.,"his hand")
		await shot("wash")
		for q in [1.0,2.2,3.2,4.2,5.2,6.2,7.3]:
			await until(func():return r.phase!="hand" or r.t-r.hand_at>q,6.,"hand")
			await shot("hand%02d"%int(q*10))
		await until(func():return r.phase=="away",8.,"away")
		await wait(.8)
		await shot("morning")
		await wait(1.0)
		await shot("morning2")
		if not args.has("stay"):
			await run_to(2.+r.FEEDER-.02,func():return r.phase!="away")
			await shot("stood")
			await run_to(2.+r.NAPE-.018,func():return r.phase!="away")
			face(r.looker.p.global_position+Vector3(0,1.47,0),1.)
			await process_frame
			await shot("neck")
			face(r.it.head(),1.)
			await process_frame
			await shot("behind")
			await run_to(2.985,func():return r.phase!="away" or r._near(r.latch(),1.3,.2))
			if r.phase=="away":
				put(r.latch()*Vector3(1,0,1)+Vector3(0,r.eye,.75),r.latch())
				await press("Open the gate")
				await wait(.7)
				await shot("latch")
		await until(func():return r.phase=="end",12.,"the end")
		for q in [.5,1.4,2.2,3.0,3.8,4.6,5.4,6.2,7.0,7.7,8.4,8.7,8.85,9.15,9.45]:
			await until(func():return r.t-r.since>q,8.,"end")
			await shot("end%03d"%int(q*100))
			if q<4.:print("END ",q," want ",r.turned_," is ",r.it.rotation.y," steps ",r.it.steps_.size()," clip ",r.it.clip," lean ",r.it.lean," nod ",r.it.nod," head ",r.it._its_yaw() if r.it.has_method("_its_yaw") else r._its_eyes().basis.get_euler())
	await until(func():return result!=null,12.,"it is over")
	check(str(result)=="completed","completed")
	print("PASS f041 ",n_shot)
	quit(0)
