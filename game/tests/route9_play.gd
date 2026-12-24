extends "res://tests/hall_fears_play.gd"
## January 9, from his chair to Route 9, with the real keys and prompts.
##   -s tests/route9_play.gd -- [play] [gentle] [shots] [speed]      the whole of it (needs a renderer)
##   -s tests/route9_play.gd -- look [desk house yard window field road]      only pictures of places
const N:=64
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
	check(m.fears.open_room("ROUTE9",true),"it opens")
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	r.done.connect(func(x):result=x)
	var from:=Time.get_ticks_msec()
	while not r.visible:await process_frame
	print("ROOM ready after ",snappedf((Time.get_ticks_msec()-from)/1000.,.1)," s")
	if args.has("speed"):process_frame.connect(_clock)
	if args.has("look"):await pictures()
	else:await play()

func put(p:Vector3,to:Vector3):
	r.cam.position=p
	var d:=to-p
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
	r.last_view=Vector2(r.pitch,r.yaw)

func go_to(what:String):
	if r.phase in ["desk","rise"]:
		r.holds.clear()
		if r.figure_below==null:r.figure_below=r.body_kept
		r.taken=r.t-20.
		r.phones.show()
		r.phones.global_transform=Transform3D(Basis(Vector3.UP,-PI/2+.22)*Basis(Vector3.RIGHT,-PI*.5),r.LAID)
	if what!="house" and not r.gone_home:
		r.gone_home=true
		r.man.show()
		r.phones.hide()
		r.door_.to=1.
		r.switch("hall",false)
	r.to(what)

func pictures():
	var every:=not Array(args).any(func(a):return a in ["desk","house","yard","window","field","road","pick"])
	args.append("shots")
	if every or args.has("desk"):
		await until(func():return r.t>5.5,20,"the desk")
		await shot("desk")
		r.pitch=-.75
		await wait(.4)
		await shot("desk_hands")
		r.pitch=.02
		r.yaw=-PI/2-.1
		await until(func():return r.t-r.since>27.5,40,"her light")
		await shot("desk_light")
		await until(func():return r.t-r.since>r.OFF_AT+.3,40,"he may")
		await shot("desk_may")
		key(KEY_E)
		for u in [.45,.75,1.0,1.35,1.8,2.3,2.8,4.]:
			await until(func():return r.t-r.taken>u,20,"off")
			await shot("off_%03d"%int(u*100))
		for u in [.5,1.,1.6,2.2]:
			await until(func():return r.phase!="rise" and r.phase!="desk" or r.phase=="rise" and r.t-r.since>u,20,"up")
			await shot("rise_%03d"%int(u*100))
	if every or args.has("house"):
		await until(func():return r.t>11.,40,"the title")
		go_to("house")
		for q in [["living",Vector3(3.2,1.62,.4),Vector3(.6,1.1,.6)],["hall",Vector3(0,1.62,.7),Vector3(0,1.1,3.9)],["mitten",Vector3(.0,1.62,2.1),Vector3(.17,0,3.0)],["back",Vector3(.9,1.62,.6),Vector3(5.,1.1,.5)]]:
			put(q[1],q[2])
			await wait(.7)
			await shot("house_"+q[0])
	if args.has("pick"):
		await until(func():return r.t>11.,40,"the title")
		go_to("house")
		put(Vector3(.0,1.62,2.1),r.LOST)
		await wait(.6)
		key(KEY_E)
		for i in 16:
			await wait(.33)
			await shot("pick_%02d"%i)
	if every or args.has("yard"):
		await until(func():return r.t>11.,40,"the title")
		go_to("yard")
		for q in [["step",Vector3(0,1.62,4.8),Vector3(.6,.6,8.)],["street",Vector3(.4,1.62,6.),Vector3(-3,1.3,14.)],["prints",Vector3(1.6,1.62,7.),Vector3(3.2,.0,7.7)],["down",Vector3(3.,1.62,7.6),Vector3(3.5,.0,7.7)],["round",Vector3(7.,1.62,6.8),Vector3(8.8,.2,3.)],["house",Vector3(11.5,1.62,6.5),Vector3(3.,1.6,1.)]]:
			put(q[1],q[2])
			await wait(.8)
			await shot("yard_"+q[0])
	if every or args.has("window"):
		go_to("yard")
		put(Vector3(9.3,1.62,2.6),Vector3(9.2,.0,.8))
		await wait(.8)
		await shot("window_stood")
		put(Vector3(9.2,1.62,.75),Vector3(5.1,1.3,.55))
		await wait(1.4)
		await shot("window_up")
		await wait(2.6)
		await shot("window_types")
		put(Vector3(6.1,1.62,.7),Vector3(5.1,1.32,.55))
		await wait(.5)
		await shot("window_near")
		key(KEY_E)
		await wait(.42)
		await shot("window_knock")
		await wait(.5)
		await shot("window_knock2")
	if every or args.has("field"):
		go_to("field")
		await until(func():return r.t>11.,40,"the title")
		for q in [["fence",Vector3(20.5,1.62,-5.4),Vector3(26.3,.8,-5.5)],["gap",Vector3(24.3,1.62,-5.3),Vector3(27.,.1,-5.6)],["after",Vector3(30.,1.62,-6.3),Vector3(40.,1.,-6.5)],["fell",Vector3(39.2,1.62,-6.5),Vector3(40.9,.0,-6.7)],["trees",Vector3(48.,1.62,-8.7),Vector3(60.,1.4,-9.8)],["behind",Vector3(36.,1.62,-6.7),Vector3(5.,1.2,.5)],["car",Vector3(52.,1.62,-8.2),Vector3(76.,1.4,-2.)]]:
			put(q[1],q[2])
			await wait(2.6 if q[0]=="car" else .8)
			await shot("field_"+q[0])
	if every or args.has("road"):
		await until(func():return r.t>11.,40,"the title")
		r.car_at=r.t-20.
		go_to("road")
		for q in [["come",Vector3(70.,1.62,-10.4),Vector3(79.,1.2,-10.8)],["there",Vector3(75.6,1.62,-10.3),Vector3(79.,.3,-10.6)],["down",Vector3(77.1,1.62,-10.3),Vector3(78.5,.0,-10.2)],["along",Vector3(78.2,1.62,-10.2),Vector3(84.,1.4,-40.)],["over",Vector3(78.,1.62,-10.2),Vector3(90.,2.,-9.)]]:
			put(q[1],q[2])
			await wait(.8)
			await shot("road_"+q[0])
		put(Vector3(77.2,1.62,-10.3),Vector3(78.5,.0,-10.1))
		r.has_it=true
		await wait(1.8)
		key(KEY_E)
		check(r.phase=="lay","he kneels")
		for u in [1.6,2.8,4.6,5.6,6.6,8.5,12.,16.]:
			await until(func():return r.t-r.since>u,20,"lay")
			await shot("lay_%04d"%int(u*100))
	print("PASS pictures ",n_shot)
	quit()

func along(to:float,fast:=1.):
	var late:float=r.t+90.
	while alive() and r.job.is_empty() and r.t<late:
		var d:float=r.yard.walked.get_closest_offset(Vector2(r.cam.position.x,r.cam.position.z))
		if d>=to:break
		var p:Vector2=r.yard.walked.sample_baked(d+1.6)
		var want:=atan2(-(p.x-r.cam.position.x),-(p.y-r.cam.position.z))
		r.yaw=lerp_angle(r.yaw,want,.12)
		r.pitch=lerpf(r.pitch,-.28,.05)
		hold(KEY_W,true)
		if args.has("shots") and int(r.t*2.)%9==0 and not taken_.has(int(r.t*2.)):
			taken_[int(r.t*2.)]=1
			await shot("way_%03d"%int(d))
		await process_frame
	hold(KEY_W,false)

var taken_:={}
func play():
	var began:float=r.t
	key(KEY_E)
	await until(func():return r.t-r.since>8.,30,"her voice")
	key(KEY_E)                                  # he can't yet: his hands only stop for a moment
	check(r.taken<0. and r.t-r.paused_<1.,"too early: they only pause")
	await until(func():return r.offered!="",60,"the headphones")
	await shot("may")
	key(KEY_E)
	check(r.taken>0.,"he takes them off")
	await until(func():return r.phase=="house",20,"on his feet")
	check(r.ears.cutoff_hz>15000.,"he hears again")
	await shot("up")
	await go(1.1,.60)
	await go(.05,.95)
	await go(.05,2.05)
	await look(r.LOST)
	await until(func():return r.offered=="Pick it up",10,"the mitten")
	await shot("mitten")
	key(KEY_E)
	for u in [.9,1.5,2.4]:
		await wait(.8)
		await shot("pick_%d"%int(u*10))
	await until(free_,20,"has it")
	check(r.has_it and not r.mitten.visible,"in his pocket")
	await look(Vector3(.1,1.1,3.95))
	await until(func():return r.offered=="Go out",10,"the door")
	key(KEY_E)
	await wait(1.4)
	await shot("push")
	await until(free_,20,"open")
	await wait(.6)
	check(r.door_.open>.95,"the door stands open")
	hold(KEY_W,true)
	await until(func():return r.phase=="yard",20,"outside")
	hold(KEY_W,false)
	check(r.man.visible and r.gone_home,"somebody types")
	await along(r.yard.stopped_at-.3)
	await look(Vector3(5.1,1.25,.5))
	await until(func():return r.done_.has("up"),10,"he looks up")
	await wait(1.2)
	await shot("looks_up")
	await go(6.15,.65)
	for i in 3:
		await look(r.GLASS_AT,.4)
		await until(func():return r.offered=="Knock",10,"the window")
		key(KEY_E)
		await wait(.75)
		await shot("knock%d"%i)
	await wait(2.2)
	await go(9.,.7)
	await along(r.yard.long_-1.7)
	check(r.done_.has("cut") and r.done_.has("mrs2"),"what he hears on the way")
	check(r.phase=="road","the road: "+r.phase)
	await look(r.SPOT)
	await until(func():return r.offered=="Kneel",15,"the place")
	await shot("place")
	if args.has("pause"):
		key(KEY_ESCAPE)
		check(r.room_paused,"pause")
		key(KEY_ESCAPE)
		check(not r.room_paused,"and on")
	key(KEY_E)
	await until(func():return r.t-r.since>9.,30,"laid down")
	await shot("laid")
	print("way: ",r.log_lines)
	var took:float=r.t-began
	var to:=Time.get_ticks_msec()+60000
	while result==null and Time.get_ticks_msec()<to:await process_frame
	check(str(result)=="completed","it ends: "+str(result))
	if args.has("speed"):
		for k in ticks:
			ticks[k].sort()
			print("  %-6s %5.1f ms   slowest twentieth %5.1f ms   (%d)"%[k,ticks[k][ticks[k].size()/2],ticks[k][int(ticks[k].size()*.95)],ticks[k].size()])
	print("PASS January 9 in ",int(took)," s")
	quit()
