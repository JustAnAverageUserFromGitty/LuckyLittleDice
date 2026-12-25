extends "res://tests/f042_play.gd"
## The nursery (F041), with the real keys and the mouse.   -s tests/f041_play.gd -- play [shots] [gentle] [end]
## end: only from the marks on. stay: he never turns round.
func _init():
	ROOM_="F041"
	super()

func face(p:Vector3,k:=.2):
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),k)
	r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	r.last_view=Vector2(r.pitch,r.yaw)

func play():
	while r.t<1.2:await process_frame
	await shot("in")
	if not args.has("end"):
		put(Vector3(-.75,r.eye,.12),r.lying_at.origin)
		await press("Take the sponge")
		await wait(1.3)
		await shot("take")
		await until(func():return r.phase=="wet" and r.job.is_empty(),8.,"the sponge")
		put(Vector3(-.5,r.eye,-1.25),Vector3(-.7,1.4,-2.1))
		var n:=0
		var from:float=r.t
		while alive() and r.phase=="wet" and r.t-from<45.:
			var x:float=-.85+1.95*clampf((r.t-from)/16.,0.,1.)
			r.cam.position.x=clampf(x,-.8,.72)
			face(Vector3(x+.05*sin(r.t*5.),1.38+.16*sin(r.t*3.1),-2.1))
			if int((r.t-from)/2.6)>n:
				n+=1
				await shot("wipe%d"%n)
			await process_frame
		check(r.phase!="wet","the wall is wet after %.0f s"%(r.t-from))
		if r.it!=null:
			put(Vector3(.62,r.eye,-1.2),r.CHEST)
			await shot("bulge")
			await press("Feel it")
			await wait(2.4)
			await shot("warm")
			await until(func():return r.phase=="hand",6.,"his hand")
			for q in [1.0,2.2,3.2,4.4,5.4,6.0]:
				await until(func():return r.t-r.hand_at>q,6.,"hand")
				await shot("hand%02d"%int(q*10))
			await until(func():return r.phase=="peel",8.,"peel")
	else:
		r.to("peel")
		await process_frame
	put(Vector3(-1.05,r.eye,-1.25),Vector3(-1.2,1.6,-2.1))
	await press("Pull it off")
	for q in [1.6,2.4,3.6]:
		await until(func():return r.job.is_empty() or r.t-r.job.at>q,6.,"strip")
		await shot("strip%02d"%int(q*10))
	await until(func():return r.phase=="marks",6.,"the marks")
	await wait(1.6)
	await shot("marks")
	await wait(2.4)
	await shot("whose")
	await until(func():return r.phase=="watched",6.,"they open")
	for q in [.7,1.5,2.4]:
		await until(func():return r.t-r.since>q,6.,"open")
		await shot("open%02d"%int(q*10))
	if args.has("gentle"):
		put(Vector3(.9,r.eye,1.2),r.DOOR+Vector3(0,1.1,0))
		await press("Leave it")
	else:
		await until(func():return r.t-r.since>4.2 or r.phase=="end",6.,"they look away")
		await shot("away")
		if not args.has("stay"):
			while alive() and r.phase=="watched":
				face(r.stands+Vector3(0,1.5,0),.12)
				if r.seen_for>.2:await at("there")
				await process_frame
		await until(func():return r.phase=="end",12.,"the end")
		for q in [.5,1.4,2.2,3.0,3.8,4.6,5.1,5.24,5.4,5.7,6.0]:
			await until(func():return r.t-r.since>q,8.,"end")
			await shot("end%03d"%int(q*100))
	await until(func():return result!=null,12.,"it is over")
	check(str(result)=="completed","completed")
	print("LOG ",r.log_lines if is_instance_valid(r) else "")
	print("PASS f041 ",n_shot)
	quit(0)
