extends "res://tests/f042_play.gd"
## The glass bridge, with the real keys and prompts.
##   -s tests/f013_play.gd -- play [gentle] [shots] [speed] [stands]    the whole of it. stands: he does not run, so he falls
## play1: the morning, up to the bridge. play2: the bridge until somebody seems to walk behind him. play3: from there over to the sheet. play4: the same
## morning again. Together they are the whole of it.
##   -s tests/f013_play.gd -- look [hut out bridge far again]           only pictures
func _init():
	ROOM_="F013"
	super()

func every(id:String,secs:Array,since_:Callable):
	for s in secs:
		await until(func():return since_.call()>s,30,id)
		await at("%s%d"%[id,int(s*100)])

func on_bridge(z:float):
	r.ringing=false
	r.read_=true
	r.opened=0.
	r.hut.door(1.)
	r.holds.clear()
	r.lid.hide()
	r.figure_below.visible=true
	r.to("bridge")
	r.cam.position=Vector3(.1,1.62,z)
	r.yaw=0.
	r.pitch=-.2
	r.place.inside(0.)

func pictures():
	var all_:=args.size()<2
	args.append("shots")
	await until(func():return r.t>.5,20,"the start")
	if all_ or args.has("hut"):
		r.lid.hide()
		r.to("hut")
		r.ringing=false
		await see("bed",Vector3(.9,1.62,16.2),Vector3(-1.2,.6,17.9),.8)
		await see("bed_near",Vector3(-.35,1.5,17.6),Vector3(-1.1,.7,17.9))
		await see("clock",Vector3(-.75,1.2,17.75),Vector3(-.62,.62,18.42))
		await see("list",Vector3(-.40,1.34,15.75),Vector3(-.42,.93,15.21))
		await see("door",Vector3(0.1,1.62,17.8),Vector3(.7,1.2,15.))
		await see("window",Vector3(-.4,1.62,17.),Vector3(1.8,1.4,16.95))
	on_bridge(-1.)
	if all_ or args.has("out"):
		r.to("path")
		await see("out",Vector3(.9,1.62,14.),Vector3(0,1.1,-20.),2.)
		await see("path",Vector3(.2,1.62,5.),Vector3(0,.8,-10.))
		await see("hut_back",Vector3(0,1.62,2.),Vector3(.5,1.4,17.))
		await see("camp_left",Vector3(.9,1.62,13.8),Vector3(-8.,1.2,9.))
		await see("camp_right",Vector3(.9,1.62,13.8),Vector3(8.,1.4,11.))
		await see("camp_back",Vector3(0,1.62,4.),Vector3(-6.,1.2,16.))
		await see("camp_far",Vector3(0,1.62,-30.),Vector3(0,3.,17.))
		await see("cable",Vector3(4.,1.62,14.),Vector3(11.,6.,30.))
		await see("cable_end",Vector3(6.,1.62,30.),Vector3(12.,1.4,36.))
	on_bridge(-1.)
	if all_ or args.has("bridge"):
		await see("first",Vector3(0,1.62,-1.2),Vector3(0,-2.,-3.4),1.2)
		await see("hammer",Vector3(1.2,1.62,-16.4),Vector3(2.0,.4,-17.7))
		await see("mark",Vector3(0,1.62,-39.5),Vector3(0,0,-40.6),.8)
		await see("deep",Vector3(0,1.62,-39.5),Vector3(0,0,-40.3),1.5)
		await see("deeper",Vector3(0,1.62,-39.5),Vector3(0,0,-40.3),6.5)
		await see("rail",Vector3(1.9,1.62,-52.),Vector3(4.,-3.,-58.),1.)
		r.mist_to=1.
		r.mist_=1.
		r.place.mist(1.)
		await see("mist",Vector3(0,1.62,-86),Vector3(0,1.2,-100.),.1)
		r.place.mist(0.)
	if args.has("ledge"):
		on_bridge(-118.8)
		r.to("run")
		r.last_gone=r.t+99.
		r.place.drop(40)
		r.place.drop(41)
		r.place.drop(42)
		r.cam.position.x=2.08
		r.done_["gap40"]=true
		for q in [["down",-.15,-1.0],["at_hands",-.75,-.62]]:
			r.cam.position.z=-120.6
			r.yaw=q[1]
			r.pitch=q[2]
			await wait(.8)
			hold(KEY_W,true)
			for i in 12:
				await wait(.17)
				await at("%s%02d"%[q[0],i])
			hold(KEY_W,false)
			await wait(.4)
	if all_ or args.has("far"):
		r.to("over")
		await see("desk",Vector3(-.3,1.62,-181.6),Vector3(.62,.9,-184.1),.8)
		await see("sheet",Vector3(.60,1.45,-183.66),r.Hut.POST,.6)
		await see("whole",Vector3(0,1.62,-182.),Vector3(0,.6,-100.),2.5)
	print("PASS pictures ",n_shot)
	quit(0)

func busy_()->bool:return alive() and not (r.job.is_empty() and r.swing.is_empty())

func morning():
	await every("wake",[2.0,3.2,4.6],func():return r.t-r.since)
	await press("Turn it off",20.)
	await every("up",[.7,1.1,2.4,4.7,6.0],func():return r.t-r.rises if r.rises>=0. else 0.)

func play():
	var all_:=not (args.has("play2") or args.has("play3") or args.has("play4"))
	if all_:
		await morning()
		await until(func():return r.phase=="hut",12,"he is up")
		await go(-.3,15.85)
		await look(r._h(r.Hut.LIST))
		await press("Read it")
		await until(func():return r.offered=="Put it down",8,"the list is up")
		await wait(1.)
		await at("reads")
		await press("Put it down")
		await rest()
		await go(.45,15.9)
		await look(r._h(r.Hut.DOOR+Vector3(-.2,1.1,0)))
		await press("Open the door")
		await wait(1.5)
		await at("door_opens")
		await rest()
		await go(.95,15.7)
		await go(.95,14.0)
		check(r.phase=="path","he is out")
		await wait(1.)
		await at("outside")
		await go(.2,4.)
		await at("path")
		await go(0,-1.4)
		if args.has("play1"):
			check(r.phase=="bridge","he is on the glass")
			await wait(1.)
			report()
			print("PASS F013 morning ",r.log_lines)
			quit(0)
			return
	if args.has("play2"):
		await until(func():return r.t>.6,20,"the start")
		on_bridge(-1.4)
	if all_ or args.has("play2"):
		await bridge()
		if args.has("play2"):
			report()
			print("PASS F013 bridge ",r.log_lines)
			quit(0)
			return
	if args.has("play3"):
		await until(func():return r.t>.6,20,"the start")
		on_bridge(-88.5)
		r.hit_at=.1
		r.look_done={13:true,29:true}
		r.mist_=1.
		r.to("steps")
	if all_ or args.has("play3"):
		await somebody()
		if r.phase!="fall":await over()
		if args.has("play3"):
			report()
			print("PASS F013 over ",r.log_lines)
			quit(0)
			return
	if args.has("play4"):
		await until(func():return r.t>.6,20,"the start")
		r._black()
	await again()

func bridge():
	r.pitch=-1.0
	await wait(1.6)
	await at("first_steps")
	r.pitch=-.2
	await go(1.3,-16.7)
	await look(Vector3(2.09,.5,-17.6))
	await press("Take the hammer")
	await every("swing",[.5,.8,1.1,1.4,1.8,2.1,2.4,2.55,2.7,3.2,3.7,4.0,4.5,4.9,5.5],func():return r.t-r.swing.get("at",r.t-99.))
	await rest()
	await go(0,-20.)
	await at("over_the_crack")
	print("REACHED ",r.reached)
	await go(0,r.place.middle(13).z+.3)
	r.pitch=-1.02
	await wait(2.4)
	await at("mark14")
	await until(func():return r.look_done.has(13),12,"the first mark")
	r.pitch=-.35
	await go(.1,r.place.middle(18).z+1.2)
	await go(.1,r.place.middle(18).z+.5)
	await until(func():return r.show_n>0,6,"the show")
	await wait(.25)
	await at("show_a")
	await wait(.7)
	await at("show_b")
	await wait(3.)
	r.pitch=-.5
	await go(.1,r.place.middle(24).z)
	await at("show_c")
	await go(1.98,-80.)
	await at("mist")
	await go(0,r.place.middle(29).z+.3)
	r.pitch=-1.02
	await until(func():return r.phase=="steps",16,"the second mark")
	await at("mark30")

func somebody():
	await wait(3.)
	await at("alone")
	if not args.has("waits"):
		await look(Vector3(0,1.2,r.cam.position.z+8.))
	await until(func():return r.seen_at>0.,12,"he turns round")
	await every("sees",[.5,1.1,1.5,1.8,2.0,2.5],func():return r.t-r.seen_at)
	await until(func():return r.phase=="run",8,"he runs")

var looked_back:=false
func over():
	if args.has("stands"):
		await until(func():return r.phase=="fall",15,"he falls")
		await every("falls",[.1,.3,.5,.7,1.0,1.4,1.8,2.4,2.8,3.2,3.6,4.0,4.4,4.8,5.1,5.3],func():return r.t-r.since)
		await until(func():return r.second,16,"the same morning")
		return
	r.yaw=0.
	r.pitch=-.32
	hold(KEY_SHIFT,true)
	var from:float=r.t
	while alive() and r.phase=="run" and r.t-from<70.:
		var g:int=r._next_gap()
		var beam:bool=g>=0 and g<=r.pane_()+1
		var x:=2.08 if beam else 0.
		hold(KEY_D,r.cam.position.x<x-.05)
		hold(KEY_A,r.cam.position.x>x+.05)
		hold(KEY_W,not beam or absf(r.cam.position.x-x)<.09 or r.cam.position.z>r.place.middle(g).z+2.0)
		if r.t-from>2.:await at("runs")
		if beam and r.place.gone(r.pane_()):await at("edge%d"%r.pane_())
		if r.pane_()==44:await at("pretends")
		if r.pane_()==55 and not looked_back:
			looked_back=true
			r.yaw=PI
			await process_frame
			await at("behind_him")
			r.yaw=0.
		await process_frame
	for k in [KEY_SHIFT,KEY_D,KEY_A,KEY_W]:hold(k,false)
	print("RUN ",snappedf(r.t-from,.1)," s, phase ",r.phase," last gone ",r.gone_at)
	check(r.phase=="over","he is over")
	await wait(1.)
	await go(.3,-183.3)
	await look(r.Hut.POST)
	await press("Sign it")
	await every("signs",[1.6,3.0],func():return r.t-r.signed)
	await until(func():return r.phase=="signed",16,"signed")
	await at("sheet_full")
	await wait(1.7)
	await at("sheet_near")
	await wait(1.6)
	await at("sheet_nearer")
	await until(func():return r.phase=="black",9,"black")

func again():
	await until(func():return r.second and r.phase=="wake",12,"the same morning")
	r.done_.erase("x")
	seen_.clear()
	await every("again",[2.2],func():return r.t-r.since)
	await press("Turn it off",20.)
	await every("again_up",[1.1,3.6,4.6,5.4,6.2,7.0,7.7,8.05,8.4,9.2,10.4,11.6],func():return r.t-r.rises if r.rises>=0. else 0.)
	await until(func():return result!=null,30,"the way back")
	print("PASS F013 ",result," ",r.log_lines if is_instance_valid(r) else "")
	quit(0)
