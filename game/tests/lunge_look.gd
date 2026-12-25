extends "res://tests/moments_look.gd"
## The last half second of the stairs, the theatre and the arcade, picture by picture.  -s tests/lunge_look.gd -- F051|F094|MARCO|F071|F001 x
func look_F051():
	r._skip()
	await frames(8)
	r.t+=20.
	r._make_crowd()
	await frames(20)
	r.stage="open"
	r.cam.position=Vector3(0,r.eye,.1)
	r.offered="Open the door"
	r._press(KEY_E)
	assert(r.opening,"the door")
	while r.went<4.26:await process_frame
	for i in 16:
		await snap("stairs%02d"%i)
		await process_frame
func look_F094():
	r._skip()
	await frames(8)
	r.t+=20.
	r.from_=[Vector3(0,1.6,0),PI,0.]
	r.phase="leave_"
	r.since=r.t-r.HIT+1.2
	r.yaw=PI
	r.pitch=0.
	while r.t-r.since<r.HIT-.04:await process_frame
	for i in 16:
		await snap("theatre%02d"%i)
		await process_frame
func look_MARCO():
	while r.t<1.1:await process_frame
	r._skip()
	while r.t<r.controls_at+.4:await process_frame
	for p in [["side",Vector3(0,1.38,-3),Vector3(1.0,0,-2.3)],["dark",Vector3(-7.4,1.38,-9),Vector3(-7.0,0,-9.9)]]:
		r.cam.position=p[1]
		r.yaw=0.
		r.seeker.at=Vector2(p[2].x,p[2].z)
		await process_frame
		r.clown.position=p[2]
		r._caught()
		var i:=0
		while r.seized>=0.:
			if i%2==0:await snap("arcade_%s%02d"%[p[0],i])
			i+=1
			await process_frame
		check_(r.veil.modulate.a==1.,"black")
		r.veil.modulate.a=0.
		r.awake.queue_free()
		r.scare=-1
		r.taken=-1.
	# The gentle version: black at once, and nobody.
	r.game.menus.flashes_ok=false
	r._caught()
	check_(r.seized<0. and r.veil.modulate.a==1. and not r.clown.visible,"gentle shows nobody")
	print("GENTLE ",r.seized," ",r.veil.modulate.a," ",r.clown.visible)
func check_(ok:bool,what:String):
	if not ok:print("FAIL ",what)
func look_F071():
	r._skip()
	await frames(8)
	r.t+=20.
	r.phase="wide"
	r.cam.position=Vector3(-.82,r.eye-.03,1.42)
	r.yaw=PI-.60
	r.pitch=-.1
	r.job={}
	r._behind_the_door()
	r.door.rotation.y=1.15
	r.phase="end"
	r.since=r.t-10.
	var i:=0
	while r.t-r.since<11.64:
		if r.t-r.since>10.3 and (i%4==0 or r.t-r.since>11.2):await snap("shelf%02d"%i)
		i+=1
		await process_frame
func look_F001():
	for kind in [false,true]:
		r.cam.position=Vector3(0,r.cam.position.y,-2.)
		r.yaw=0.
		r.pitch=0.
		r.peripheral=kind
		r.warning=1.
		r.caught=true
		r.attack_side=1.
		r.launch=Vector3(.68,0,-1.72) if not kind else Vector3(.42,0,-1.35)
		r.retreat=Vector3(.17,0,-.96)
		r.scare=0.
		var i:=0
		while r.scare>=0.:
			if i%3==0:await snap("shop_%d_%02d"%[int(kind),i])
			i+=1
			await process_frame
