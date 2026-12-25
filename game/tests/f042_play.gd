extends "res://tests/hall_fears_play.gd"
## The greenhouse, with the real keys and prompts.
##   -s tests/f042_play.gd -- play [gentle] [shots] [speed] [caught] [slow]      the whole of it (needs a renderer)
## play1, play2, play3: only the chores, only from the threads on the door, only the run. Together they are the whole of it.
## tap: E is only tapped, never held. click: with the mouse instead of E, held. keepcan: he goes to the door with the can still in his hand.
##   The three belong to people who play it differently from the one who built it: with each of them the lines have to come off.
##   -s tests/f042_play.gd -- look [place can legs under door]                    only pictures
var ROOM_:="F032" if get_script().resource_path.contains("f032") else "F042"
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	if args.has("gentle"):m.menus.flashes_ok=false
	check(m.fears.open_room(ROOM_,true),"it opens")
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	if args.has("gentle"):r.mild=true
	r.done.connect(func(x):result=x)
	var from:=Time.get_ticks_msec()
	while not r.visible:await process_frame
	print("ROOM ready after ",snappedf((Time.get_ticks_msec()-from)/1000.,.1)," s")
	if args.has("speed"):
		process_frame.connect(_clock)
		process_frame.connect(_slow)
	if args.has("look"):await pictures()
	else:await play()

## Which moment a slow frame belongs to.
var before_:=0
func _slow():
	var now:=Time.get_ticks_usec()
	if before_>0 and now-before_>16000 and is_instance_valid(r) and not r.closed:print("SLOW %.0f ms  at %.2f  %s  last: %s"%[(now-before_)/1000.,r.t,r.phase,r.done_.keys().slice(-2)])
	before_=now

func put(p:Vector3,to:Vector3):
	r.cam.position=p
	var d:=to-p
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
	r.last_view=Vector2(r.pitch,r.yaw)

func see(id:String,p:Vector3,to:Vector3,s:=.35):
	put(p,to)
	await wait(s)
	await shot(id)

func pictures():
	var every:=args.size()<2
	args.append("shots")
	await until(func():return r.t>5.2,20,"the title")
	r.done_.face=true
	if every or args.has("place"):
		await see("in",Vector3(0,1.62,-.6),Vector3(0,1.4,-6))
		await see("note",Vector3(-.9,1.5,-.5),r.House_.NOTE)
		await see("junes",Vector3(-.1,1.62,-1.8),Vector3(-.95,.95,-2.2))
		await see("right",Vector3(.1,1.62,-1.6),Vector3(1.1,.9,-2.8))
		await see("web",Vector3(-.75,1.45,-2.3),Vector3(-1.38,1.3,-2.42))
		await see("vent",Vector3(.1,1.62,-2.5),Vector3(.9,2.1,-2.5))
		await see("far",Vector3(0,1.62,-4.9),Vector3(0,.7,-7.3))
		await see("back",Vector3(0,1.62,-6.3),Vector3(0,1.3,0))
		await see("lamp",Vector3(.1,1.62,-5.2),Vector3(0,2.24,-6.3))
	print("PASS pictures ",n_shot)
	quit(0)

var seen_:={}
## When the picture was black, and that it came back.
var blacks:=[]
func _process(_dt:float)->bool:
	if is_instance_valid(r) and "veil" in r and r.visible:
		var on_:bool=r.veil.visible and r.veil.modulate.a*r.veil.color.a>.97
		if on_ and (blacks.is_empty() or blacks[-1][1]>=0.):blacks.append([snappedf(r.t,.1),-1.,r.phase if "phase" in r else ""])
		elif not on_ and not blacks.is_empty() and blacks[-1][1]<0.:blacks[-1][1]=snappedf(r.t,.1)
	return false

func at(id:String):
	if not seen_.has(id):
		seen_[id]=true
		await shot(id)

func press(words:String,limit:=12.):
	await until(func():return r.offered==words,limit,words)
	key(KEY_E)
	await process_frame

func busy_()->bool:return alive() and not (r.job.is_empty() and r.pouring.is_empty() and r.falls.is_empty())
func rest():await until(func():return not busy_(),14.,"his hands are free")

func tie(id:String):
	var q:Array=r.TIES[id]
	await go(q[1].x,q[1].z)
	await look(q[0])
	await until(func():return r._tie_here()==id and r.offered!="",8.,"the thread "+id)
	if args.has("tap"):
		key(KEY_E)
		return
	if args.has("click"):
		mouse(true)
		return
	hold(KEY_E,true)
	key(KEY_E)

func mouse(down:bool):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	Input.parse_input_event(e)

## The can is in his hand or stands on something. Never in the air.
var floats:=0
func _can():
	if not alive() or r.falls.get("what","")=="caught":return
	var at:Vector3=r.place.can.global_position
	if at.y<.12:return
	var mine:bool=r.felt.has(1) and (r.felt[1].palm as Transform3D).origin.distance_to(r.place.can.global_transform*r.GRIP)<.16
	if not mine:floats+=1

## Every line once, in the order a stranger would take them. Then he has to be further than before.
func anyhow():
	# twice round at most: two of them shake at any time, and he lets go of those
	for id in ["post","basket","bar","cane","post","basket","bar","cane"]:
		if r.phase!="ties" or r.ties[id].fall>=0.:continue
		await tie(id)
		await wait(.5)
		if args.has("shots"):await shot("any_"+id)
		await until(func():return r.job.is_empty() or r.phase!="ties",9,"his hand is back")
		if args.has("click"):mouse(false)
		await rest()
		if r.freed>=2 or r.wrongs>=2:break
	print("ANYHOW freed ",r.freed," wrongs ",r.wrongs," phase ",r.phase)
	await wait(2.)
	check(r.freed>=2 or r.wrongs>=2,"the lines come off, whichever way he takes them")
	if r.phase=="ties" and r.freed+r.wrongs<2:
		print("FAIL locked: four lines pulled, and nothing has happened")
		quit(1)

## As if he had done all that comes before.
func skip(to_run:=false):
	r.done_.face=true
	for p in r.place.pots:if p.name!="":p.wet=1.
	for v in r.place.vents:
		v.to=0.
		v.a=0.
	r.door_to=0.
	r.door_a=0.
	r.done_.put=true
	put(Vector3(0,1.62,-6.0),Vector3(0,1.,-8.))
	await until(func():return r.done_.has("tied"),10,"tied")
	r.to("ties")
	if to_run:
		for id in ["post","basket"]:
			r.ties[id].fall=5.
			r.ties[id].node.hide()
		r.freed=2
		r.cam.position=r.UNDER
		r.yaw=PI
		r._goes()

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if args.has("play3"):
		await skip(true)
		await last()
		return
	if not args.has("play2"):await chores()
	else:
		await skip()
		await go(.05,-1.0)
	if args.has("play1"):
		report()
		print("PASS the chores")
		quit(0)
		return
	await threads()
	if args.has("play2"):
		report()
		print("PASS the threads ",r.log_lines)
		quit(0)
		return
	await last()

func chores():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	await wait(1.)
	await shot("start")
	# the can. On the way he walks into one he has not seen
	hold(KEY_W,true)
	await until(func():return r.done_.has("face"),20,"the thread in his face")
	hold(KEY_W,false)
	await wait(.45)
	await shot("face")
	await rest()
	await go(0.,-6.3)
	await look(r.CAN_AT+Vector3(0,.15,0))
	await press("Take it")
	await wait(1.)
	await shot("take")
	await rest()
	check(r.has_can,"he has it")
	await go(.45,-6.35)
	await shot("carry")
	await look(r.House_.BARREL+Vector3(0,.8,0))
	await press("Fill it")
	await wait(1.4)
	await shot("fill")
	await rest()
	check(r.full,"it is full")
	await go(0.,-5.95)
	check(r.thread.fall<0. and r.threads_down==1,"it hangs there again")
	await look(Vector3(0,1.6,-4.4))
	await go(0.,-5.1)
	await look(Vector3(0,1.6,-4.4),.4)
	await shot("again")
	await press("Pull it down")
	await wait(1.1)
	await shot("down")
	await rest()
	check(r.threads_down==2,"and he takes it down")
	for i in [4,3,2,1,0]:
		var p:Dictionary=r.place.pots.filter(func(q):return q.name==r.House_.JUNES[i][0])[0]
		await go(-.12,p.at.z+.05)
		await look(p.at+Vector3(0,.2,0),.5)
		await press("Water "+p.name.capitalize())
		await wait(1.35)
		if i in [4,2,0]:await shot("water_%d"%i)
		await rest()
		check(p.wet>0.,"wet")
	check(r.mild or r.lamp_leg,"there is something on the last lamp")
	await go(.28,-2.4)
	await look(Vector3(.85,1.75,-2.5),.5)
	await press("Shut it")
	for k in 3:
		await wait(.55)
		await shot("vent_%d"%k)
	await rest()
	await until(func():return r.door_to==0. and r.door_a<.01,12,"the wind shuts the door")
	if r.thread.fall<0.:
		await go(0.,-3.75)
		await look(Vector3(0,1.6,-4.4),.4)
		await press("Pull it down")
		await rest()
	await go(.2,-5.1)
	await look(Vector3(0,2.24,-6.3),.6)
	await shot("lamp")
	await go(.28,-5.4)
	await look(Vector3(.85,1.75,-5.5),.5)
	await press("Shut it")
	await rest()
	process_frame.connect(_can)
	if not args.has("keepcan"):
		await go(0.,-6.2)
		await look(r.CAN_AT+Vector3(0,.2,0),.5)
		await press("Put it back")
		await rest()
		check(not r.has_can,"put away")
	await until(func():return r.done_.has("tied"),10,"it has been at the door")
	await look(Vector3(0,1.2,0),.6)
	await shot("to_the_door")
	await go(.05,-1.0)
	await look(r.LATCH,.5)
	await shot("at_the_door")
	await press("Open")
	if args.has("keepcan"):
		for k in 4:
			await wait([.55,.45,.35,.6][k])
			await shot("down_%d"%k)
		check(not r.has_can and r.place.can.global_position.y<.02,"it stands on the floor")
	await wait(1.7)
	await shot("held")
	await until(func():return r.phase=="ties",12,"it will not")
	await rest()
func threads():
	if args.has("tap") or args.has("click"):await anyhow()
	else:await one_by_one()
	await until(func():return r.phase=="comes",12,"it comes")
	check(floats==0,"the can hangs in the air for %d pictures"%floats)
	await hides()

func one_by_one():
	# one that shakes: he feels it and lets go
	var bad:String=r.held[0]
	await tie(bad)
	await until(func():return not r.pull.is_empty() and r.pull.k>.3,8,"his fingers on it")
	await shot("shakes")
	hold(KEY_E,false)
	await rest()
	check(r.wrongs==0 and r.ties[bad].fall<0.,"nothing happened")
	if args.has("wrong"):
		await tie(r.held[0])
		await until(func():return r.wrongs==1,8,"pulled the wrong one")
		hold(KEY_E,false)
		await rest()
	for n in 2:
		var good:String=r.ties.keys().filter(func(i):return r.ties[i].fall<0. and not i in r.held)[0]
		await tie(good)
		await until(func():return r.pull.is_empty() or r.pull.k>.5,8,"pulling")
		await shot("off_%d"%n)
		await until(func():return r.ties[good].fall>=0.,8,"it comes off")
		await shot("fell_%d"%n)
		hold(KEY_E,false)
		if r.phase=="ties":await rest()

func hides():
	if r.mild:
		await look(Vector3(0,2.,-3.))
		await until(func():return r.phase=="run",20,"it goes over")
	else:
		await rest()
		await look(Vector3(0,2.6,-.4),.5)
		await wait(1.)
		await shot("roof_0")
		await go(0.,-3.2)
		await look(Vector3(0,2.7,-.9),.5)
		await wait(1.2)
		await shot("roof_1")
		if args.has("caught"):
			await until(func():return r.caught==1,20,"it finds him")
			await wait(.15)
			await shot("caught")
			await until(func():return r.phase=="run",20,"and leaves him")
		else:
			await go(0.,-6.35)
			await look(Vector3(-.05,.5,-7.),.4)
			await press("Get under")
			await wait(1.9)
			for k in 26:
				await wait(.6)
				await shot("under_%02d"%k)
				if r.phase!="under":break
			await until(func():return r.phase=="run",12,"the rain")
func report():
	print("BLACK [from, to, where] ",blacks)
	for k in ticks:
		var a:Array=ticks[k]
		a.sort()
		print("SPEED %-8s frames %5d  middle %.1f ms  slowest 1%% %.1f ms  worst %.1f ms"%[k,a.size(),a[a.size()/2],a[int(a.size()*.99)],a[-1]])

func last():
	if args.has("end"):                         # only what comes when he is out
		r.phase="fall"
		r.cam.position=Vector3(.1,1.0,1.6)
		r.yaw=0.
		r._out()
		for s in [2.8,4.4,5.4,6.45,6.7,7.0,7.5,8.0,8.5,8.62,8.68,8.74,8.8,8.9,9.1,9.3,9.45]:
			while alive() and r.phase=="out" and r.t-r.falls.at<s:await process_frame
			if not alive():break
			await shot("out_%.2f"%s)
			if s==9.45 and not args.has("gentle"):check(r.done_.has("on_it"),"it sits on the glass")
		var ms:=Time.get_ticks_msec()+9000
		while alive() and Time.get_ticks_msec()<ms:await process_frame
		check(not alive(),"and that is the end")
		print("PASS the end")
		quit(0)
		return
	await rest()
	hold(KEY_W,true)
	await until(func():return r.falls.get("what","")=="through" or r.cam.position.z>-3.6,12,"through the thread")
	await wait(.35)
	await shot("through")
	hold(KEY_W,false)
	await until(func():return r.falls.is_empty(),6,"through")
	for id in r.ties.keys():
		if r.ties[id].fall>=0.:continue
		await tie(id)
		await until(func():return r.ties[id].fall>=0. or r.phase!="run",8,"torn off")
		if args.has("click"):mouse(false)
		else:hold(KEY_E,false)
		await rest()
		await shot("torn")
	await go(.05,-1.0)
	await look(r.LATCH,.35)
	await press("Open")
	for k in 9:
		await wait(.55)
		if r.phase!="latch":break
		await shot("latch_%d"%k)
		if k==2:print("HAND on the pull, off by ",r._in_fingers(1,false)-r.PULL,"  palm ",r.felt[1].palm.basis if r.felt.has(1) else "-", " fix ",r.felt[1].get("fix") if r.felt.has(1) else "-")
	await until(func():return r.phase!="latch",9,"it")
	for k in 30:
		if not alive():break
		await shot("fall_%02d"%k)
		await wait(.05 if k<10 else .2 if k<14 else .7)
	var log_:Array=r.log_lines.duplicate() if is_instance_valid(r) else []
	var struck:int=r.shock.struck if is_instance_valid(r) else -1
	while is_instance_valid(r) and not r.closed:await process_frame
	print("LOG ",log_," hits ",struck)
	report()
	check(result=="completed","finished: %s"%[result])
	print("PASS Tension Map")
	quit(0)
