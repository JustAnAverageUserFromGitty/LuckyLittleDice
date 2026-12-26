extends "res://tests/f042_play.gd"
## Cabin Pressure (F083), with the real keys.   -s tests/f083_play.gd -- play1 | play2 | play3 [shots] [gentle] | look
## play1: the belt, the walk to the back, the drop, both trolleys. play2: from the engine to the end. play3: he never gets out of the aisle, and
## never raises the blind. gentle: the whole flight without anything.
func _init():
	ROOM_="F083"
	super()

func busy_()->bool:return alive() and not r.job.is_empty()

func pictures():
	args.append("shots")
	await until(func():return r.t>5.2,20,"the title")
	for id in ["l1","l2","off","bump1","bump2","sign","drop"]:r.done_[id]=0.
	await wait(1.)
	r.pitch=-.05
	r.yaw=-.3
	await wait(.3)
	await shot("seat")
	r.yaw=1.35
	r.pitch=-.12
	await wait(.3)
	await shot("window")
	r.yaw=0.
	r.pitch=-1.0
	await wait(.3)
	await shot("lap")
	r.phase="speed"
	r.sits={}
	r.me_.hide()
	r.eye=r.TALL
	await see("aisle_front",Vector3(0,1.62,-2.2),Vector3(0,1.2,-14.))
	await see("aisle_back",Vector3(0,1.62,-12.),Vector3(0,1.3,1.))
	await see("her",Vector3(0,1.62,-15.4),Vector3(0,1.15,-16.9))
	await see("lav",Vector3(0,1.62,-.4),Vector3(0,1.2,1.3))
	await see("folk",Vector3(0,1.62,-8.6),Vector3(-1.1,.9,-9.6))
	r.cabin.light("full",true)
	await see("full",Vector3(0,1.62,-6.),Vector3(0,1.2,-14.))
	r.cabin.light("dark",true)
	for k in 24:r.folk.brace(k,true)
	r.cabin.drop_masks(r.t)
	r.nose=-.27
	await wait(1.6)
	await see("masks",Vector3(0,1.62,-6.),Vector3(0,1.2,-14.))
	r.nose=0.
	r.cabin.light("full",true)
	r.cabin.low()
	r.cabin.woods.set_meta("at",r.t)
	await wait(1.5)
	await see("woods",Vector3(-1.35,1.21,-12.5),Vector3(-4.,1.0,-13.4))
	print("PASS pictures ",n_shot)
	quit(0)

## Down the aisle to there, looking where he goes. Into a seat when the trolley comes, if he does that.
func go_z(z:float,hides:=true,limit:=60.):
	var from:float=r.t
	while alive() and not r.ending and r.t-from<limit:
		if not r.sits.is_empty() and r.sits.at!=r.MINE:
			hold(KEY_W,false)
			if r.offered=="Get up":
				await wait(.2)
				key(KEY_E)
			await process_frame
			continue
		if absf(r.cam.position.z-z)<.2:break
		if hides and r.rolling!=0 and not r.gone_by and r.offered=="Into the seat" and r.hit_at<0.:
			hold(KEY_W,false)
			key(KEY_E)
			await process_frame
			await at("into_seat%d"%r.pass_n)
			continue
		if not hides and r.rolling!=0 and r.hits==0:hold(KEY_W,false)
		else:hold(KEY_W,true)
		var to_:float=0. if z<r.cam.position.z else PI
		r.yaw=lerp_angle(r.yaw,to_,.2)
		r.pitch=lerpf(r.pitch,-.12,.1)
		if r.pass_n>0 and r.rolling!=0 and absf(r.cabin.trolley.position.z-r.cam.position.z)<4.:await at("trolley%d"%r.pass_n)
		if r.done_.has("engine") and r.t-r.done_.engine<.7:await at("engine")
		if r.done_.has("bend") and r.t-r.done_.bend>2.:await at("bent")
		if r.pass_n==2 and r.rolling!=0:await at("masks")
		await process_frame
	hold(KEY_W,false)
	check(r.t-from<limit,"it takes him %.1f s to z %.1f"%[r.t-from,z])

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	await at("start")
	if args.has("play2"):
		r.done_.merge({"l1":0.,"l2":0.,"off":0.,"bump1":0.,"bump2":0.,"sign":0.,"drop":0.,"one":0.,"level":0.})
		r._lay_belt(1.)
		r.belted=false
		r.sits={}
		r.me_.hide()
		r.eye=r.TALL
		r.cam.position=Vector3(0,r.TALL,-3.4)
		r._falls()
		r.pass_n=1
		r.to("back")
		await wait(2.)
	else:
		await press("Open the belt",25.)
		await wait(.8)
		await at("belt")
		await until(func():return r.sits.is_empty(),8.,"he stands")
		await at("stands")
		await go_z(.5,true,30.)
		await press("Try the door",4.)
		await wait(.9)
		await at("door")
		await rest()
		await until(func():return r.phase=="back",12.,"back again")
		if not r.soft:await at("dark")
	await go_z(r.cabin.row_z(8)+.10,not args.has("play3"),110.)
	print("AT THE SEAT %.1f, hits %d"%[r.t,r.hits])
	if args.has("play3"):check(r.hits>0,"nobody was hit")
	await press("Sit down",20.)
	await press("Fasten the belt",6.)
	await wait(1.)
	await at("buckle")
	await rest()
	if not r.soft:
		await until(func():return r.done_.has("st2"),9.,"the worst of it")
		await at("storm")
		await until(func():return r.phase=="calm",16.,"it is over")
		await wait(5.)
		r.yaw=-.35
		await at("calm")
	r.yaw=.6
	if args.has("play3"):await until(func():return r.phase=="window",26.,"it goes up by itself")
	else:
		await press("Raise the blind",14.)
		await wait(.75)
		await at("blind")
	if not r.soft:
		await until(func():return r.done_.has("look1") and r.t-r.done_.look1>.9,5.,"the trees")
		await at("trees")
		await until(func():return r.done_.has("look2") and r.t-r.done_.look2>.8,5.,"she")
		await at("she")
		await until(func():return r.ending,5.,"the end")
		for i in 5:
			await wait(.05)
			await at("end%d"%i)
	await until(func():return result!=null or not alive(),14.,"he leaves")
	report()
	print("PASS ",args)
	quit(0)
