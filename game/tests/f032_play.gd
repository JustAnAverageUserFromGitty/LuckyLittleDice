extends "res://tests/f042_play.gd"
## The attic, with the real keys and prompts.
##   -s tests/f032_play.gd -- play [gentle] [shots] [speed] [caught] [slow]      the whole of it (needs a renderer)
## play1: only the boxes. play2: only June's house. play3: from the window on. Together they are the whole of it.
##   -s tests/f032_play.gd -- look [place house doll outside]                    only pictures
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
		await see("hatch",Vector3(-.5,1.62,-1.9),Vector3(-.62,-.6,-.8))
		await see("boxes",Vector3(.1,1.5,-1.5),Vector3(.7,.2,-.4))
		await see("card",Vector3(.10,1.0,-.95),Vector3(.11,.33,-.40))
		await see("chair",Vector3(-.2,1.2,-3.5),Vector3(-1.,.5,-4.2))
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
		r.sheets.flat.hide()
		r.sheets.lump.show()
		r.lady.head.rotation=Vector3(0,-1.12,0)
		await see("abed",Vector3(.6,1.35,-5.3),Vector3(1.3,.6,-5.6))
		p.shut(r.lady,0.)
		await see("beside",r.LIE,r.lady.head.global_position)
	if every or args.has("outside"):
		r.out_.eye.show()
		r.out_.lid_k=1.
		await see("lid",Vector3(.12,1.60,-5.70),Vector3(0,1.7,-6.4),.4)
		r.out_.lid_to=0.
		await see("eye",Vector3(.12,1.60,-5.70),Vector3(0,1.7,-6.4),.8)
		r.out_.eye.hide()
		r.done_.unfold=true
		r.parts.screen=r.TRUE_.duplicate()
		p.set_piece(p.real.screen,r.TRUE_[0],r.TRUE_[1])
		r.roof=-1.94
		r.roof_to=-1.95
		p.great.show()
		p.great_sun.visible=true
		r._hand_comes()
		for u in [2.0,2.7,4.2,5.4,6.4,8.0,10.0,13.4]:
			await until(func():return r.t-r.out_.from>u,30,"the hand")
			await see("hand_%02d"%int(u),r.LIE,Vector3(-.3,1.9,-5.) if u>9. else Vector3(-.5,.9,-2.2),.05)
			await see("hand_b%02d"%int(u),Vector3(.55,1.55,-1.3) if u<7. else Vector3(-.1,1.5,-3.4),Vector3(-.4,.9,-3.) if u<7. else Vector3(.4,1.2,-5.6),.05)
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
		await go(.10,-4.4)
		await go(-.62,-3.0)
		await go(-.66,-2.2)
		await go(-.35,-1.62)
		var s:Vector3=r.Attic.SPOTS[i][0]
		await go(s.x*.8,-1.10)
		await look(s+Vector3(0,.3,0),.4)
		if r.offered=="":print("AT ",r.cam.position," ",r.yaw," ",r.pitch," act ",r.act," job ",r.job.is_empty()," box ",r.box," put ",r.put_n)
		await press("Take June's box")
		await wait(.9)
		await shot("lift%d"%i)
		await rest()
		check(r.box==i,"he has box %d"%i)
		await shot("carry%d"%i)
		await go(-.35,-1.62)
		await go(-.68,-2.3)
		await go(-.55,-3.2)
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
	await go(-.30,-5.5)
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
	await eyes_to(p+Vector2(.35 if id=="screen" else .2,0),.6)
	await until(func():return r._piece_seen()==id and r.offered!="",6,"sees the "+id)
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
			var at:Vector2=r.parts[r.grip.id][0]
			if at.distance_to(w)<.05:break
			await eyes_to(w-r.grip.off,.034)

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
	await until(func():return r.phase=="right",5,"she can see the door")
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
		await wait(1.4)
		await shot("black")
		await until(func():return r.done_.has("struck"),8,"it looks in")
		for k in 5:
			await wait(.12)
			await shot("eye%d"%k)
		await until(func():return r.phase=="opens",8,"he is back on his feet")
		await look(Vector3(-1.6,1.9,-3.4),.5)
		for k in 4:
			await wait(.7)
			await shot("roof%d"%k)
		if args.has("caught"):
			await until(func():return r.phase=="bed",20,"picked up")
			check(r.caught==1,"it picked him up")
		else:
			await go(-.1,-4.1)
			await go(.50,-4.10)
			await look(Vector3(1.05,.62,-4.75),.3)
			await press("Get in behind the screen")
		await until(func():return r.t-r.out_.from>1.0 and r.falls.is_empty(),8,"lying")
		await look(Vector3(-.6,.8,-2.2),.4)
		for k in 9:
			await wait(.75)
			await shot("hand%02d"%k)
		await look(Vector3(.3,1.75,-5.3),.6)
		for k in 14:
			await wait(.8)
			if k==3:await look(Vector3(.6,1.10,-5.55),.4)
			var b=r.out_.paw.bones
			var e:Transform3D=b.global_transform*b.get_bone_global_pose(b.find_bone("index2"))
			print("TIP ",snappedf(r.t-r.out_.from,.1)," ",e*Vector3(0,.057,0)," from his face ",(e*Vector3(0,.057,0)).distance_to(r.cam.position))
			await shot("over%02d"%k)
		await until(func():return r.done_.has("click"),16,"a click")
		for k in 5:
			await wait(.55)
			await shot("beside%d"%k)
		await until(func():return r.phase=="run",12,"up")
		await shot("up")
		if not args.has("straight"):
			await go(-.35,-3.9)
			await go(-.68,-2.4)
			await go(-.45,-1.75)
			await look(Vector3(-.62,.7,-.78),.3)
			await press("Push")
			await wait(1.3)
			await shot("push")
			await rest()
		await go(-.25,-2.9) if not args.has("straight") else null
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
		await shot("free")
		await look(r.lady.n.position+Vector3(0,.4,0),.3)
		await shot("behind_him")
	await go(-.68,-2.6)
	await go(-.55,-1.62)
	await look(Vector3(-.62,.1,-.98),.3)
	await press("Climb down")
	print("STEPS ",r.steps_n," ",r.log_lines," hits ",r.shock.struck)
	for k in 28:
		if not alive():break
		await wait(.6)
		await shot("down%02d"%k)
	while is_instance_valid(r) and not r.closed:await process_frame
	report()
	check(result=="completed","finished: %s"%[result])
	print("PASS Joint Custody")
	quit(0)
