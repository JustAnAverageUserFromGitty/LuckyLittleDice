extends "res://tests/f042_play.gd"
## The workshop's way back (F001), with the real keys: the two lights in the dark that come nearer.
##   -s tests/dark_play.gd -- [shots] [speed] MODE
## good: he turns his light on every pair. stand: he stands and does nothing. flee: he runs for the desk and looks at none of it.
## gentle: there is nothing of the kind.
func _init():
	ROOM_="F001"
	super()

func play():
	while r.t<r.INTRO_END+.4:await process_frame
	put(Vector3(0,r.eye,-20.),Vector3(0,1.4,0))
	r.back=true
	r.chores.took_water()
	r.water_time=r.t
	r.threshold=999.                   # the crickets have their own test
	r.torch.visible=true
	var from:float=r.t
	var last_:=-1
	var pic:=-1
	while r.t-from<48. and alive():
		if r.cam.position.z>-1.6:break
		if r.taken>=0.:
			hold(KEY_W,false)
			hold(KEY_SHIFT,false)
			var p:=int(r.taken/.13)
			if p!=pic:
				pic=p
				if r.takes==1:await shot("taken%03d"%int(r.taken*100))
				else:await process_frame
			else:await process_frame
			continue
		var there:bool=r.shine_at>=0. and r.shine_shut<0.
		if there and r.shine_near*10+r.sent_off*100!=last_:
			last_=r.shine_near*10+r.sent_off*100
			await wait(.2)
			await shot("eyes%d_%d"%[r.sent_off,r.shine_near])
			continue
		if args.has("good") and there and r.t-r.shine_at>.55:
			hold(KEY_W,false)
			var d:Vector3=r.shine.position-r.cam.position
			r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.22)
			r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),.22)
		elif args.has("stand"):hold(KEY_W,false)
		else:
			# home: through the gates
			var gate:float=-15. if r.cam.position.z<-15.4 else -4.8 if r.cam.position.z<-5.2 else -.6
			var to_:=Vector3(0,0,gate)
			if r.cam.position.x<-.7 or absf(r.cam.position.x)>.7:to_.z=minf(gate,r.cam.position.z+1.2)
			var d:Vector3=to_-r.cam.position
			r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.14)
			r.pitch=lerpf(r.pitch,-.05,.1)
			hold(KEY_W,true)
			hold(KEY_SHIFT,args.has("flee"))
		await process_frame
	hold(KEY_W,false)
	hold(KEY_SHIFT,false)
	print("DARK ",r.log_dark," sent off ",r.sent_off," takes ",r.takes," after ",snappedf(r.t-from,.1)," s at ",r.cam.position)
	if args.has("good"):check(r.takes==0 and r.sent_off>=1,"the light keeps it away: %d taken, %d sent off"%[r.takes,r.sent_off])
	if args.has("stand"):check(r.takes>=1,"it comes")
	if r.mild:check(r.takes==0 and r.sent_off==0,"nothing in the gentle one")
	if not args.has("stand"):check(r.cam.position.z>-1.8,"he is home")
	if args.has("home"):
		# To the desk, the glass down, and what comes then.
		r.chores.took_water()
		r.pitch=0.
		var till:float=r.t+4.
		while r.chores.reach()!="desk" and r.t<till:
			var d:Vector3=Vector3(0,r.eye,-.75)-r.cam.position
			if d.length()>.12:r.cam.position+=d.normalized()*.03
			r.yaw=lerp_angle(r.yaw,PI,.1)
			await process_frame
		check(r.chores.reach()=="desk","he can reach the desk")
		r._press(KEY_E)
		if r.mild:check(r.homing<0. and r.exiting>=0.,"the gentle one just goes home")
		else:
			check(r.homing>=0.,"and then the light goes")
			for s in [.5,1.2,2.45,3.2,4.8,5.9,6.36,6.5,6.7,6.95]:
				while alive() and r.homing>=0. and r.homing<s:await process_frame
				await shot("home%03d"%int(s*100))
			while alive() and r.homing>=0.:await process_frame
			check(r.exiting>=1.,"he sits in front of it")
			await wait(.5)
			await shot("home_back")
		var ms:=Time.get_ticks_msec()+9000
		while alive() and Time.get_ticks_msec()<ms:await process_frame
		check(not alive(),"and that is the end")
	print("PASS the way back ",args)
	quit(0)
