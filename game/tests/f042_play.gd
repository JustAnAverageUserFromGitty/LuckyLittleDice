extends "res://tests/hall_fears_play.gd"
## The greenhouse, with the real keys and prompts.
##   -s tests/f042_play.gd -- play1 [shots] [gentle]      the errand: the garden, June's pots, the roof, the big house
##   play2      the web on the fig, she shows herself, he runs, under the bench, and out from under it
##   play3      the wind and the door, she comes after him, the door on her, and her young
##   play2 stands / play2 net / play2 moves               he stands still, runs into a net, moves under the bench: he has to do it again
##   play2 tap  E is only tapped, never held              play1 gentle, play2 gentle: without her
##   look [garden place big her]                          only pictures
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
	r.done_.merge({"face":true,"door_face":true,"line1":true,"line2":true,"line3":true,"line4":true})
	if every or args.has("garden"):
		await see("start",Vector3(.1,1.62,7.35),Vector3(0,1.4,0))
		await see("left",Vector3(.1,1.62,5.2),Vector3(-4.,.8,2.))
		await see("table",Vector3(.1,1.62,5.2),Vector3(3.2,.7,6.4))
		await see("house",Vector3(.1,1.62,1.6),Vector3(0,1.6,9.))
		await see("door",Vector3(.05,1.62,1.9),Vector3(0,1.3,-3.))
	r.to("chore")
	if every or args.has("place"):
		await see("in",Vector3(0,1.62,-.6),Vector3(0,1.4,-6))
		await see("junes",Vector3(-.1,1.62,-1.8),Vector3(-.95,.95,-2.2))
		await see("right",Vector3(.1,1.62,-1.6),Vector3(1.1,.9,-2.8))
		await see("far",Vector3(0,1.62,-4.9),Vector3(0,1.0,-8.3))
	r.to("big")
	if every or args.has("big"):
		await see("big_in",Vector3(0,1.62,-8.6),Vector3(0,1.7,-12.4))
		await see("web",Vector3(.9,1.62,-9.6),Vector3(0,1.9,-12.2))
		await see("net1",Vector3(-2.3,1.62,-10.6),Vector3(-2.3,1.2,-12.3))
		await see("lemon",Vector3(2.4,1.62,-10.9),Vector3(3.42,.6,-11.7))
		await see("cross",Vector3(2.3,1.62,-14.8),Vector3(-1.4,1.2,-16.4))
		await see("fig_back",Vector3(.34,1.62,-15.1),Vector3(0,1.8,-12.4))
		await see("fern",Vector3(-2.3,1.62,-15.6),Vector3(-2.6,.8,-21.))
		await see("desk",Vector3(-.6,1.62,-27.6),Vector3(.1,.7,-29.2))
		await see("walt",Vector3(-1.2,1.62,-21.9),Vector3(-.35,.05,-21.35))
		await see("boots",Vector3(2.3,1.62,-21.4),Vector3(-1.,1.9,-26.))
		await see("lilies",Vector3(2.2,1.62,-26.6),Vector3(3.42,.7,-27.6))
		await see("back",Vector3(2.3,1.62,-28.1),Vector3(1.6,1.9,-8.))
		await see("up",Vector3(0,1.62,-16.),Vector3(.2,4.4,-13.5))
	if every or args.has("her"):
		await see("her_web",Vector3(.45,1.62,-10.3),Vector3(0,2.0,-12.2))
		for q in r.big.sheets:q.n.hide()
		await see("her_bare",Vector3(.45,1.62,-10.3),Vector3(0,2.0,-12.2))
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

func report():
	print("BLACK [from, to, where] ",blacks)
	for k in ticks:
		var a:Array=ticks[k]
		a.sort()
		print("SPEED %-8s frames %5d  middle %.1f ms  slowest 1%% %.1f ms  worst %.1f ms"%[k,a.size(),a[a.size()/2],a[int(a.size()*.99)],a[-1]])

## Where she is, from one picture to the next: she walks or falls, and never jumps.
var her_was:=Vector3.INF
var caught_:=0
var leaps:=[]
func _her():
	if not alive() or r.mild:return
	if args.has("trace") and r.phase in ["run","out"] and Engine.get_process_frames()%12==0:print("TRACE %.1f he %s she %s gap %.2f pace %.2f go %.2f %s"%[r.t-r.since,r.cam.position,r.her.at,r._gap(),r.her.pace,r.going,r.falls.get("what","")])
	if r.caught!=caught_:
		caught_=r.caught
		print("CAUGHT %d at %s, she at %s, %.1f s after the start"%[caught_,r.cam.position,r.her.at,r.t-r.since])
	var p:Vector3=r.her.at
	if her_was!=Vector3.INF and p.distance_to(her_was)>(.75 if r.phase in ["out","bang","quiet"] and not r.drop.is_empty() or r.phase in ["through","door","dead"] else .40) and r.veil.modulate.a<.95:leaps.append([snappedf(r.t,.1),r.phase,r.falls.get("what",""),snappedf(p.distance_to(her_was),.01)])
	her_was=p

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	process_frame.connect(_her)
	if args.has("play2"):
		await jump_to("ropes")
		await web_()
	elif args.has("play3"):
		await jump_to("out")
		await door_()
	else:
		await errand()
	report()
	check(leaps.is_empty(),"she was somewhere else all at once: %s"%[leaps])
	print("LOG ",r.log_lines if alive() else [])
	print("PASS ",args)
	quit(0)

func jump_to(to_:String):
	r.done_.merge({"face":true,"door_face":true,"line1":true,"line2":true,"line3":true,"line4":true,"walt":true})
	for p in r.place.pots:if p.name!="" and not p.has("fig"):p.wet=1.
	for v in r.place.vents:
		v.to=0.
		v.a=0.
	if to_=="ropes":
		put(Vector3(0,1.62,-9.4),Vector3(0,1.5,-12.))
		r.to("ropes")
		return
	for id in r.big.ropes:
		r.big.ropes[id].fall=5.
		r.big.ropes[id].node.hide()
	for q in r.big.sheets:q.falls=1.
	r.roped=3
	r.big.sheet_there=false
	put(Vector3(0,1.62,-10.),Vector3(0,1.5,0.))
	r.her.tall_to=.3
	var m:=Vector3(-(r.big.RIDGE-r.big.EAVE),-r.big.HALF,0).normalized()
	r.her.put(Vector3(.5,r.big.roof_y(.5)-.07,-12.9),m,Vector3.BACK)
	r.rain_to=1.
	r.speed=1.05
	r.to("quiet")

func water(name_:String,x:float,z:float,shot_:=""):
	var p:Dictionary=r.place.pots.filter(func(q):return q.name==name_)[0]
	await go(x,z)
	await look(p.at+Vector3(0,.2,0),.5)
	await press("Water "+(name_ if p.has("big") else name_.capitalize()))
	await wait(1.35)
	if shot_!="":await shot(shot_)
	await rest()
	check(p.wet>0.,"wet "+name_)

func errand():
	process_frame.connect(_can)
	await wait(3.)
	await shot("start")
	await go(0.,3.)
	await shot("garden")
	await go(0.,.7)
	await go(0.,-1.)
	check(r.phase=="chore","he is inside")
	hold(KEY_W,true)
	await until(func():return r.done_.has("face"),20,"the thread in his face")
	hold(KEY_W,false)
	await wait(.45)
	await shot("face")
	await rest()
	await go(0.,-6.2)
	await look(r.CAN_AT+Vector3(0,.15,0))
	await press("Take it")
	await wait(1.)
	await shot("take")
	await rest()
	check(r.has_can,"he has it")
	await go(.30,-6.25)
	await look(r.House_.BARREL+Vector3(0,.8,0))
	await press("Fill it")
	await wait(1.4)
	await shot("fill")
	await rest()
	check(r.doses==5,"it is full")
	for i in [4,3,2,1,0]:await water(r.House_.JUNES[i][0],-.12,r.House_.JUNES[i][1]+.05,"water_%d"%i if i in [4,1] else "")
	for z in [-2.5,-5.5]:
		await go(.28,z+.1)
		await look(Vector3(.85,1.75,z),.5)
		await press("Shut it")
		await wait(.8)
		await shot("vent")
		await rest()
	check(r._first_done(),"all done in here")
	await go(.30,-6.25)
	await look(r.House_.BARREL+Vector3(0,.8,0))
	await press("Fill it")
	await rest()
	await go(0.,-7.6)
	hold(KEY_W,true)
	if r.mild:
		await until(func():return r.cam.position.z<-8.6,8,"through")
		hold(KEY_W,false)
	else:
		await until(func():return r.done_.has("door_face"),12,"the second thread")
		hold(KEY_W,false)
		await wait(.4)
		await shot("wipe")
		await wait(.62)
		for k in 10:
			await wait(.066)
			await shot("over_face")
		await rest()
	await go(0.,-9.4)
	await look(Vector3(0,1.9,-12.),.5)
	await shot("big")
	await go(2.3,-9.7)
	await water("the lemon",2.45,-11.6,"lemon")
	for k in 14:
		await wait(.30)
		await shot("sleeve")
	await go(2.3,-14.8)
	await go(-2.3,-14.8)
	await water("the big fern",-2.45,-17.9,"fern")
	await go(-2.3,-21.0)
	await look(r.big.boot.global_position,.8)
	await wait(1.)
	await shot("walt")
	await go(2.3,-21.2)
	await go(2.3,-24.5)
	await look(Vector3(0,1.8,-29.),.5)
	await shot("deep")
	await water("the lilies",2.45,-27.5,"lilies")
	check(r.phase=="ropes","only the fig is left")
	check(floats==0,"the can hangs in the air for %d pictures"%floats)

func rope(id:String,x:float,z:float):
	await go(x,z)
	await look(r.ROPES[id][0],.6)
	await until(func():return r.offered=="Pull it off",8.,"the rope "+id)
	if args.has("tap"):key(KEY_E)
	else:
		hold(KEY_E,true)
		key(KEY_E)
	await until(func():return not r.pull.is_empty() and r.pull.k>.5,8.,"pulling "+id)
	await shot("rope_"+id)
	await until(func():return r.big.ropes[id].fall>=0.,8.,"it comes off")
	hold(KEY_E,false)

func web_():
	await wait(.5)
	await shot("before")
	await rope("left",-.62,-10.05)
	await rest()
	await look(Vector3(0,2.,-12.2),.5)
	await wait(1.)
	await shot("leg")
	await rope("right",.62,-10.05)
	await rest()
	await look(Vector3(0,2.,-12.2),.5)
	await shot("moves")
	await go(2.3,-9.8)
	await go(2.3,-14.8)
	await rope("back",.30,-14.75)
	if r.mild:
		await until(func():return r.phase=="leave",12,"only a web")
		await rest()
		await go(2.3,-14.8)
		await go(2.3,-9.6)
		await go(0.,-8.8)
		await go(0.,-1.2)
		hold(KEY_W,true)
		r.yaw=PI
		await until(func():return not alive(),14,"out")
		check(result=="completed","finished")
		return
	await until(func():return r.phase=="sees",5,"she shows herself")
	for k in 26:
		await wait(.15)
		await shot("sees")
		if r.phase!="sees":break
	await until(func():return r.phase=="run",5,"run")
	if args.has("stands"):
		await until(func():return r.caught==1,8,"she has him")
		for k in 5:
			await wait(.09)
			await shot("caught")
		await until(func():return r.falls.is_empty() and r.phase=="run",8,"once more")
	if args.has("net"):
		await go(2.3,-15.6)
		hold(KEY_W,true)
		r.yaw=0.
		await until(func():return r.falls.get("what","")=="stuck",8,"stuck")
		hold(KEY_W,false)
		for k in 8:
			await wait(.25)
			await shot("stuck")
		await until(func():return r.falls.get("what","")=="caught",8,"she has him")
		await until(func():return r.falls.is_empty() and r.phase=="run",8,"once more")
	await runs_back()
	await go(.0,-28.0,.4)
	await look(Vector3(0,.6,-29.),.12)
	await press("Get under",4.)
	if args.has("moves"):
		await until(func():return r.desk_at>0.,9,"she is there")
		await wait(3.)
		hold(KEY_D,true)
		await until(func():return r.caught==1,8,"she has found him")
		hold(KEY_D,false)
		await until(func():return r.falls.is_empty() and r.phase=="run",8,"once more")
		await runs_back()
		await go(.0,-28.0,.4)
		await look(Vector3(0,.6,-29.),.12)
		await press("Get under",4.)
	for k in 40:
		await wait(.5)
		await shot("under")
		if r.phase!="under":break
	await until(func():return r.phase=="above",12,"on the ceiling")
	await wait(.6)
	await press("Get out",5.)
	await rest()
	await look(r.her.at,.5)
	await shot("ceiling")
	for q in [[2.3,-27.8],[2.3,-24.5],[2.3,-21.2],[-2.3,-21.2],[-2.3,-18.],[-2.3,-14.8],[2.3,-14.8],[2.3,-12.6]]:
		await go(q[0],q[1])
		if not r.dangle.is_empty():
			for c in [KEY_W,KEY_A,KEY_S,KEY_D]:hold(c,false)
			for k in 13:
				await until(func():return r.dangle.is_empty() or r.dangle.get("u",0.)>.4+k*.6,9.,"she hangs there")
				await shot("dangle")
			await until(func():return r.dangle.is_empty(),9.,"she goes up again")
			await go(q[0],q[1])
		await look(r.her.at,.3)
		await shot("ceiling")
		if r.phase!="quiet":break
	print("NOISE ",r.noise," ",r.phase)
	check(r.phase=="quiet" and r.caught==int(args.has("stands"))+int(args.has("net"))+int(args.has("moves")),"he gets past below her")

func runs_back():
	r.yaw=0.
	await go(-2.2,-15.0,.35)
	await shot("run")
	await go(-2.3,-18.,.35)
	var to_:Vector3=r.her.at-r.cam.position
	r.yaw=atan2(-to_.x,-to_.z)
	await wait(.10)
	await shot("behind")
	await go(-2.2,-21.2,.35)
	await go(2.2,-21.3,.35)
	await go(2.3,-24.5,.35)
	await go(2.1,-27.7,.35)
	print("GAP at the bench ",r._gap()," caught ",r.caught)

func door_():
	for k in 3:
		await wait(.4)
		await shot("roof")
	hold(KEY_W,true)
	r.yaw=PI
	await until(func():return r.phase=="bang",9,"the wind")
	hold(KEY_W,false)
	await look(r.her.at,.25)
	for k in 5:
		await wait(.18)
		await shot("drops")
	await until(func():return r.phase=="out",4,"out")
	if args.has("stands"):
		await until(func():return r.falls.get("what","")=="caught",9,"she has him")
		await until(func():return r.falls.is_empty() and r.phase=="out",8,"once more")
	hold(KEY_W,true)
	r.yaw=PI
	while alive() and r.phase=="out":
		r.yaw=PI+clampf(r.cam.position.x*1.2,-.5,.5)
		if r.cam.position.z>-5.2 and not seen_.has("look_back"):
			seen_.look_back=true
			hold(KEY_W,false)
			await look(r.her.at+Vector3(0,.4,0),.28)
			await shot("look_back")
			hold(KEY_W,true)
			r.yaw=PI
		await process_frame
	hold(KEY_W,false)
	check(r.caught==int(args.has("stands")),"she is not faster than he is")
	for k in 9:
		await wait(.13)
		await shot("through")
	await until(func():return r.phase=="door",5,"the door")
	if not args.has("tap"):hold(KEY_E,true)
	for k in 9:
		await shot("door")
		print("AT ",r.her.at," up ",r.her.up," face ",r.her.face," head ",r.her.head()," cam ",r.cam.position,r.cam.rotation," size ",r.her.size," door ",r.place.door.global_transform)
		await wait(.45)
		if r.phase!="door":break
	await until(func():return r.phase=="dead",14,"it is shut")
	hold(KEY_E,false)
	while alive() and r.phase=="dead" and not r.ended:
		await shot("dead")
		if alive() and r.crowd.one.size()>450 and not seen_.has("pour"):
			seen_.pour=true
			await wait(1.6)
			for i in 6:print("POUR ",r.crowd.one[i*70].p," ",r.crowd.one[i*70].late," shown ",r.crowd.many.visible_instance_count)
		if not alive():break
		var u:float=r.t-r.falls.at
		await wait(.6 if u<5. else (.35 if u<11.6 else .07))
	check(result=="completed","finished: %s"%[result])

## He stops when she lets herself down in front of him, as he is told to.
func go(x:float,z:float,near:=.14):
	var late:float=r.t+13.
	while free_() and (not "dangle" in r or r.dangle.is_empty()) and Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>near and r.t<late:
		var to:=Vector2(x-r.cam.position.x,z-r.cam.position.z)
		var want:=atan2(-to.x,-to.y)
		r.yaw=lerp_angle(r.yaw,want,.10 if film else .2)
		r.pitch=lerpf(r.pitch,-.08,.08)
		hold(KEY_W,absf(angle_difference(r.yaw,want))<.5)
		await process_frame
	hold(KEY_W,false)
