extends "res://tests/f042_play.gd"
## The attic, with the real keys and prompts.
##   -s tests/f032_play.gd -- play [gentle] [shots] [speed] [caught] [slow]      the whole of it (needs a renderer)
## play1: only the boxes. play2: only June's house. play3: from the window on. Together they are the whole of it.
##   -s tests/f032_play.gd -- look [place house doll crowd]                    only pictures
func pictures():
	var every:=args.size()<2
	args.append("shots")
	await until(func():return r.t>5.2,20,"the title")
	var p=r.place
	r.frozen=true
	if every or args.has("dark"):
		await see("dark",Vector3(-.02,1.62,-1.42),Vector3(0,1.3,-6))
	p.bulb.to=1.
	if every or args.has("place"):
		await see("in",Vector3(-.02,1.62,-1.42),Vector3(0,1.2,-6),.8)
		await see("left",Vector3(.0,1.62,-2.7),Vector3(-1.2,.6,-4.4))
		await see("house",Vector3(-.2,1.62,-3.3),Vector3(1.28,.9,-3.3))
		await see("bed",Vector3(-.2,1.55,-4.3),Vector3(1.2,.6,-5.5))
		await see("window",Vector3(0,1.62,-4.9),Vector3(0,1.6,-6.4))
		await see("back",Vector3(-.2,1.62,-5.4),Vector3(-.3,1.1,0))
		await see("shelf",Vector3(-.2,1.55,-1.6),Vector3(-.2,1.2,-.1))
		await see("shelf_r",Vector3(.2,1.55,-1.3),Vector3(1.5,.7,-.3))
		await see("tea",Vector3(-.1,1.35,-2.75),Vector3(-.95,.15,-3.32))
		await see("cases",Vector3(-.5,1.2,-2.6),Vector3(-1.7,.6,-3.5))
		await see("sill",Vector3(-.1,1.60,-5.35),Vector3(0,1.45,-6.4))
		await see("ties",Vector3(-.1,1.62,-3.55),Vector3(.05,2.4,-4.42))
		await see("hatch",Vector3(-.5,1.62,-1.9),Vector3(-.62,-.6,-.8))
		await see("boxes",Vector3(.1,1.5,-1.5),Vector3(.7,.2,-.4))
		await see("card",Vector3(.10,1.0,-.95),Vector3(.11,.33,-.40))
		await see("chair",Vector3(-.2,1.2,-3.5),Vector3(-1.,.5,-4.2))
	if every or args.has("far"):
		await see("over",Vector3(-.1,1.62,-1.7),Vector3(0,1.35,3.),.6)
		r.put_n=3
		for i in 3:r._box(i).hide()
		await see("low",Vector3(.5,1.3,-1.5),Vector3(.62,.35,.5),.6)
		await see("through",Vector3(.60,.80,-.05),Vector3(.1,.6,4.),.8)
		await see("far",Vector3(0,1.62,1.1),Vector3(0,.7,6.),.8)
		await see("far_back",Vector3(0,1.62,5.6),Vector3(0,.8,0.),.8)
		await wait(1.5)
		await see("far_again",Vector3(0,1.62,1.3),Vector3(0,.5,6.),.8)
		await see("near",Vector3(0,1.2,3.6),Vector3(1.3,.5,4.2),.4)
		await see("back_to",Vector3(.2,1.62,1.3),Vector3(-.4,1.1,-6.),.4)
		r.put_n=0
	if every or args.has("house"):
		await see("small",r.STAND,Vector3(1.27,.82,-3.3),.8)
		await see("small_bed",Vector3(1.02,1.02,-3.45),Vector3(1.40,.82,-3.62))
		await see("small_hatch",Vector3(.95,1.10,-3.15),Vector3(1.22,.78,-2.98))
		await see("key",Vector3(.70,.95,-3.45),Vector3(1.0,.65,-3.6))
	if every or args.has("doll"):
		r._stand_up()
		r.lady.n.show()
		r.lady.n.global_transform=Transform3D(Basis(),Vector3(-.1,0,-4.9))
		p.shut(r.lady,0.)
		await see("doll",Vector3(-.1,.65,-3.9),Vector3(-.1,.36,-4.9))
		await see("face",Vector3(-.02,.62,-4.55),Vector3(-.1,.545,-4.9))
		p.shut(r.lady,1.)
		await see("shut",Vector3(-.02,.62,-4.55),Vector3(-.1,.545,-4.9))
		r.lady.n.global_transform=r._bed_pose("lies")
		r.lady.head.rotation=Vector3(0,-1.12,0)
		await see("abed",Vector3(.6,1.35,-5.3),Vector3(1.3,.6,-5.6))
		p.shut(r.lady,0.)
		await see("beside",r.LIE,r.lady.head.global_position)
	if every or args.has("crowd"):
		var c=r.crowd
		var all:=func():for k in c.who.size():if not c.who[k].next.is_empty():c._goes(k)
		put(Vector3(-.12,1.62,-4.66),Vector3(-.3,.6,0))
		r._they_stand(0)
		all.call()
		await see("rows",Vector3(-.12,1.62,-4.66),Vector3(-.25,.7,-1.))
		await see("rows_near",Vector3(-.12,1.62,-4.66),Vector3(-.2,.35,-3.5))
		await see("rows_small",r.STAND,Vector3(1.27,.82,-3.25),.4)
		r._they_stand(3)
		all.call()
		await see("rows3",Vector3(-.12,1.62,-4.66),Vector3(-.25,.7,-1.))
		c.all_home()
		all.call()
		r.tries=4
		r._gather_round()
		await wait(1.2)
		all.call()
		await see("round",r.BACK,Vector3(-.75,.45,-3.1),.3)
		await see("round_small",r.STAND,Vector3(1.27,.82,-3.25),.4)
		c.all_home()
		r._lane()
		await wait(1.2)
		all.call()
		await see("lane",r.BACK,Vector3(-.62,.5,-1.2),.3)
		c.all_home()
		all.call()
		c.gather(r.RIM,{"size":.7})
		all.call()
		await see("rim",Vector3(-.62,.17,-.86),Vector3(-.5,.75,-2.),.3)
		c.all_home()
		all.call()
		r._on_bed(7)
		all.call()
		await see("bedside",r.LIE,Vector3(1.0,.75,-4.5),.3)
		await see("bedside2",r.LIE,Vector3(.6,.80,-4.9),.3)
		var h:Transform3D=c.who[32].body
		put(Vector3(.08,1.60,-5.56),Vector3(.17,1.64,-6.2))
		r.place.draw_(r.place.curtain,0.)
		await see("open",Vector3(.08,1.60,-5.56),Vector3(.17,1.64,-6.2),.3)
		r.falls={"at":r.t,"from":r.cam.position,"yaw":r.yaw,"pitch":r.pitch,"her":h}
		c.who[32].held=true
		for k in [.05,.12,.17,.30,.45]:
			r._flies(k)
			await see("flies%02d"%int(k*100),r.cam.position,Vector3(.17,1.64,-6.2),.02)
		r.falls={}
	print("PASS pictures ",n_shot)
	quit(0)

func busy_()->bool:return alive() and not (r.job.is_empty() and r.act.is_empty() and r.falls.is_empty())
func at_house():
	await go(.30,-3.32)
	await look(r.Attic.HOUSE+Vector3(-.2,.1,-.4),.4)

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if args.has("play3"):
		await skip(true)
		await last()
		return
	if args.has("play2"):await skip()
	else:await chores()
	if not args.has("play1"):await puzzle()
	if args.has("play1") or args.has("play2"):
		report()
		print("PASS part ",r.log_lines)
		quit(0)
		return
	await last()

func skip(to_window:=false):
	r.place.bulb.to=1.
	for i in 3:
		r._box(i).transform=Transform3D(Basis(Vector3.UP,r.Attic.PLACES[i][1]),r.Attic.PLACES[i][0])
	r.put_n=3
	r.done_.stood=1.
	r._solids()
	put(Vector3(-.1,1.62,-4.6),Vector3(1.2,.9,-3.3))
	if not to_window:
		r.held_her=true
		r.to("carry")
		return
	r.done_.unfold=true
	r._sheet_off()
	r.parts.chest=[Vector2(1.18,-1.45),PI*.5] if not args.has("near") else [Vector2(-.4,-2.6),0.]
	r.place.set_piece(r.place.real.chest,r.parts.chest[0],r.parts.chest[1])
	r._pose("lies")
	r.to("right")

func chores():
	await wait(.8)
	await shot("start")
	await go(-.40,-2.2)
	await look(r.CHAIN_AT,.4)
	await press("Pull the chain")
	await wait(1.25)
	await shot("chain")
	await until(func():return r.phase=="chore",6,"light")
	await rest()
	await wait(.4)
	await shot("light")
	for i in 3:
		await go(-.10,-4.4)
		await go(-.38,-3.0)
		await go(-.50,-2.2)
		await go(-.35,-1.62)
		var s:Vector3=r.Attic.SPOTS[i][0]
		await go(s.x*.8,-1.10)
		if i==1 and not r.mild:
			await look(r.SITS_AT+Vector3(0,.3,0),.5)
			check(r._on_box(),"one of them sits on it")
			await shot("sits")
			await press("Put her back")
			for k in 7:
				await wait(.5)
				await shot("back%d"%k)
			await rest()
			check(r.crowd.at_home(r.SITS) and not r._on_box(),"and is on her shelf again")
		await look(s+Vector3(0,.3,0),.4)
		if r.offered=="":print("AT ",r.cam.position," ",r.yaw," ",r.pitch," act ",r.act," job ",r.job.is_empty()," box ",r.box," put ",r.put_n)
		await press("Take June's box")
		await wait(.9)
		await shot("lift%d"%i)
		await rest()
		check(r.box==i,"he has box %d"%i)
		await shot("carry%d"%i)
		await go(-.35,-1.62)
		await go(-.50,-2.3)
		await go(-.38,-3.0)
		await go(-.10,-3.6)
		if i==2:await shot("card")
		await go(-.22,-4.9)
		var p:Vector3=r.Attic.PLACES[i][0]
		await go(-.38,p.z)
		await look(p+Vector3(0,.3,0),.3)
		await press("Put it down")
		await wait(1.0)
		await shot("set%d"%i)
		await rest()
		check(r.put_n==i+1 and r.box<0,"it stands there")
		if i==0:
			await go(.10,-4.4)
			await at_house()
			await press("Look inside")
			await wait(1.3)
			await shot("inside")
			check(r.place.small.box0.position.distance_to(r.Attic.PLACES[0][0])<.01,"the small one has it too")
			key(KEY_S)
			await until(func():return r.bent.is_empty(),4,"up")
		if i==1 and not r.mild:
			await look(Vector3(-.62,.4,-1.6),.7)
			await shot("stands")
			check(r.sheets.stand.visible,"somebody stands there")
	# under the shelf into the other half, and out again
	for p in [Vector2(-.10,-3.6),Vector2(-.38,-3.0),Vector2(-.50,-2.2),Vector2(.1,-1.6),Vector2(.58,-1.0)]:await go(p.x,p.y)
	await shot("low")
	check(r.far.open_(),"the way in is free")
	await go(.58,.65)
	await go(0.,1.6)
	await go(0.,4.6)
	check(r.far.inside(),"he is in the other half")
	await shot("other")
	await look(Vector3(0,1.,0),.8)
	await wait(1.)
	await shot("other_back")
	if not r.mild:check(r.far.turned>20,"they have turned their heads: %d"%r.far.turned)
	for p in [Vector2(0.,1.5),Vector2(.58,.6),Vector2(.58,-1.1),Vector2(-.50,-2.2),Vector2(-.38,-3.0),Vector2(-.10,-4.4)]:await go(p.x,p.y)
	check(not r.far.inside() and r.eye>1.3,"and out again: %.2f"%r.eye)
	await go(-.30,-5.5)
	if not r.mild:check(r.crowd.moved>=1,"they have been about")
	await look(r.her.global_position,.4)
	await shot("her")
	await press("Take her")
	await wait(1.15)
	await shot("her1")
	await rest()
	await wait(.3)
	await shot("her2")
	check(r.phase=="carry","he has her")

## His eyes go to a place on the small floor.
func eyes_to(p:Vector2,s:=.7):
	var n:=int(s*30)
	for i in n:
		var d:Vector3=r.place.to_small(Vector3(p.x,0,p.y))-r.cam.position
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.22)
		r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),.22)
		await process_frame

func take(id:String):
	var p:Vector2=r.parts[id][0]
	while r.phase=="puzzle" and not r.mild and r._nearest_comer()<(.85 if r.tugs<3 else .0):await pick_off()
	await eyes_to(p+Vector2(.35 if id=="screen" else .2,0),.6)
	await until(func():return r._piece_seen()==id and r.offered.begins_with("Take") or r.phase!="puzzle" and r.offered!="",6,"sees the "+id)
	key(KEY_E)
	await until(func():return not r.grip.is_empty() and r.t-r.grip.at>.8,4,"holds the "+id)

func turn_to(a:float):
	for i in 16:
		if absf(angle_difference(r.grip.turn,a))<.22:break
		key(KEY_R)
		await wait(.12)

func put_piece(to:Vector2,way:=[]):
	for w in way+[to]:
		for i in 90:
			if r.grip.is_empty():
				print("LOST it ",r.log_lines," tugs ",r.tugs," comer ",r._nearest_comer())
				check(false,"he still holds it")
			var at:Vector2=r.parts[r.grip.id][0]
			if at.distance_to(w)<.05:break
			await eyes_to(w-r.grip.off,.034)

func pick_off(n:=-1):
	var i:int=r._comers()[0]
	await until(func():
		var d:Vector3=r.place.to_small(r.crowd.who[i].p+Vector3(0,.22,0))-r.cam.position
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.3)
		r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),.3)
		return r.offered=="Pick her off" and r.doll_==i,5,"sees her")
	key(KEY_E)
	if n>=0:
		for s in [.36,.62,.95,1.25,1.5]:
			await until(func():return r.act.is_empty() or r.t-r.act.at>s,3,"picks")
			await shot("pick%d_%d"%[n,int(s*100)])
	await wait(.1)
	await until(func():return r.act.is_empty(),3,"let go")
	check(r.crowd.at_home(i),"she is where she belongs")

## He only looks on. They come, he picks one off, and "tug": he lets them have him.
func they_come():
	await eyes_to(Vector2(-.2,-3.2),.5)
	await until(func():return r._nearest_comer()<(1.3 if not args.has("tug") else .75),30,"they walk in June's house")
	await shot("come")
	for k in 2:
		await pick_off(k)
	if args.has("tug"):
		await eyes_to(Vector2(-.2,-3.2),.5)
		await until(func():return r.tugs==1,40,"they have him")
		for s in [.6,1.5,1.9,2.8,3.2,3.92,4.0,4.3,4.6,5.2,6.2]:
			await until(func():return r.act.is_empty() or r.t-r.act.at>s,6,"held")
			await shot("tug%03d"%int(s*100))
		await until(func():return r.act.is_empty(),6,"let go")
		check(r.crowd._comers_gone() if r.crowd.has_method("_comers_gone") else r._comers().is_empty(),"all at home again")
		r.tugs=3                      # that is enough for this play: from now on they keep away from him
		await wait(2.4)
		await at_house()
		await press("Look inside")
		await wait(1.2)

func puzzle():
	await at_house()
	await press("Put her to bed")
	for k in 6:
		await wait(.55)
		await shot("tuck%d"%k)
	await until(func():return r.phase=="puzzle",8,"she is in bed")
	check(r.her_pose=="sits","and sits up")
	await wait(.4)
	await shot("sits")
	if not r.mild:await they_come()
	await take("chest")
	await shot("chest")
	await turn_to(PI*.5)
	# in his way first: on the hatch
	await put_piece(Vector2(-.62,-.85),[Vector2(-.3,-2.0)])
	await shot("on_hatch")
	key(KEY_E)
	await wait(1.6)
	check(not r.judge(r.parts.screen,r._shape("chest",r.parts.chest[0],r.parts.chest[1])[0]).out,"that is the way out")
	await take("chest")
	await put_piece(Vector2(1.0,-1.55),[Vector2(-.2,-1.9)])
	await shot("chest2")
	key(KEY_E)
	await wait(1.4)
	await take("screen")
	await wait(.6)
	await shot("screen")
	await turn_to(PI*.5)
	await put_piece(Vector2(.45,-5.35),[Vector2(-.3,-3.2),Vector2(-.1,-4.9)])
	await shot("screen2")
	print("AT ",r.parts," fits ",r._fits("screen",r.parts.screen[0],r.parts.screen[1]))
	await until(func():return r.offered=="Set it down",5,"it can stand there")
	key(KEY_E)
	if not r.mild and r.tugs==0:
		await until(func():return r.act.get("what","")=="tugged",6,"he does not get away without it")
		for u in [1.5,2.9,3.87,3.95,4.2,4.4,4.6,4.8,4.92]:
			await until(func():return r.act.is_empty() or r.t-r.act.at>=u,7,"on")
			await shot("chest_%03d"%int(u*100))
	await until(func():return r.phase=="right",15,"she can see the door")
	for k in 8:
		await wait(1.0)
		await shot("right%d"%k)

func last():
	await until(func():return r.phase=="window",14,"the curtain at the window")
	check(r.place.curtain.k>.98,"it is shut")
	await shot("window")
	await go(.1,-5.45)
	await look(Vector3(.4,1.55,-6.2),.4)
	await press("Open it")
	await wait(1.1)
	await shot("open")
	if r.mild:
		await until(func():return r.phase=="leave",12,"she is early")
		await shot("early")
	else:
		await wait(.9)
		await shot("asleep")
		for k in 4:
			await until(func():return r.done_.has("opens%d"%[30,34,31,33][k]),6,"the next one's eyes")
			await wait(.1)
			await shot("eyes%d"%k)
		await until(func():return r.done_.has("struck"),8,"she comes off the sill")
		for k in 6:
			await wait(.07)
			await shot("jump%d"%k)
		await until(func():return r.phase=="stand",8,"he is back on his feet")
		await wait(.35)
		await shot("stand")
		check(r.crowd.nearest_foot()[1]>=0 and r.crowd.who.filter(func(d):return d.how==0 and d.p.y<.1).size()>=14,"they stand between him and the hatch")
		if args.has("caught"):
			await until(func():return r.phase=="taken",20,"put to bed")
			for k in 7:
				await shot("taken%d"%k)
				await wait(.10)
			await until(func():return r.phase=="bed",20,"put to bed")
			check(r.caught==1,"they put him to bed")
		else:
			await go(.35,-4.62)
			await look(Vector3(1.05,.62,-4.75),.3)
			await shot("stand2")
			await press("Get in behind the screen")
			await until(func():return r.phase=="bed" and r.falls.is_empty(),8,"lying")
		await look(Vector3(-.2,.7,-3.2),.4)
		for k in 5:
			await wait(1.1)
			await shot("push%d"%k)
		await until(func():return r.done_.has("stands"),12,"the drawers are on the hatch")
		await look(Vector3(1.0,.75,-4.5),.4)
		await until(func():return r.offered=="Shut your eyes",12,"what dolls do")
		if args.has("open"):
			await until(func():return r.done_.has("helped"),20,"somebody shuts them for him")
			await shot("helped")
		else:
			for k in 4:
				await wait(1.2)
				await shot("bed%d"%k)
			key(KEY_E)
			await wait(1.2)
			check(r.veil.modulate.a>.95,"his eyes are shut")
			await shot("shut")
			key(KEY_E)
			await wait(.7)
			await shot("peep")
			check(r.done_.has("peeps"),"and he looks too soon")
			await wait(.6)
			key(KEY_E)
		await until(func():return r.done_.has("click"),16,"a click")
		check(r.crowd.who.all(func(d):return d.how!=0 or d.p.y>.1 or not d.next.is_empty()),"they have gone back")
		for k in 5:
			await wait(.55)
			await shot("beside%d"%k)
		await until(func():return r.phase=="run",12,"up")
		await wait(.4)
		await shot("up")
		if not args.has("straight"):
			await go(-.10,-3.6)
			await go(-.45,-2.4)
			await go(-.45,-1.75)
			await look(Vector3(-.62,.7,-.78),.3)
			await press("Push")
			await wait(1.3)
			await shot("push")
			await rest()
			await go(-.25,-2.9)
		await at_house()
		await press("Move the drawers")
		await until(func():return r.t-r.bent.at>1.0,4,"over it")
		if args.has("caught"):
			await until(func():return r.caught==2,30,"she has him")
			for k in 6:
				await shot("has%d"%k)
				await wait(.25)
			await until(func():return not r.bent.has("look"),6,"gone")
		await take("chest")
		var n:=0
		for i in 400:
			if r.free_way:break
			await eyes_to(Vector2(.62,-1.45),.034)
			if i%45==0:
				await shot("drag%d"%n)
				n+=1
		check(r.free_way,"it is off the hatch, after %d of her steps"%r.steps_n)
		await until(func():return r.bent.is_empty(),5,"up")
		await wait(.45)
		await shot("lane")
		await look(Vector3(-.62,.3,-1.),.3)
		await shot("lane2")
	await go(-.68,-2.6)
	await go(-.55,-1.62)
	await look(Vector3(-.62,.1,-.98),.3)
	await press("Climb down")
	print("STEPS ",r.steps_n," ",r.log_lines," hits ",r.shock.struck)
	for k in 48:
		if not alive():break
		await wait(.6 if not r.done_.has("rungs_out") else .13)
		await shot("down%02d"%k)
	while is_instance_valid(r) and not r.closed:await process_frame
	report()
	check(result=="completed","finished: %s"%[result])
	print("PASS Joint Custody")
	quit(0)
