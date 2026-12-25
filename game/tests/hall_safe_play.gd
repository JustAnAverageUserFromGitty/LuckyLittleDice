extends "res://tests/hall_fears_play.gd"
## The two fears that keep one waiting for it, and only hit at the very end: -s tests/hall_safe_play.gd -- F071|F094 [gentle] [shots] [film] [pause] [speed]
## Real keys, F9 to the table. Fails if there is a single hit in either of them.
func wall():
	due=0 if gentle_() else (4 if args[0]=="F071" else 1)     # one, at the very end. Among the shelves three before it
	if args[0]=="F071":await shelves()
	else:await theatre()

## speed: a minute of it is enough. The heaviest views come in that time.
func _clock():
	super()
	if is_instance_valid(r) and r.t>56.:
		for k in ticks:
			var a:Array=ticks[k]
			a.sort()
			print("SPEED %-8s frames %5d  middle %.1f ms  slowest 1%% %.1f ms  worst %.1f ms"%[k,a.size(),a[a.size()/2],a[int(a.size()*.99)],a[-1]])
		quit()

func shelves():
	await until(func():return r.phase=="timer",8.,"control")
	await shot("start")
	if film:await wait(2.)
	await go(r.KNOB.x-.05,1.30)
	await look(r.KNOB)
	await use("Turn on the light")
	await wait(1.2)
	await shot("switch")
	await until(func():return free_() and r.phase=="fetch",8.,"light")
	await wait(1.)
	await go(.5,1.5)
	await look(Vector3(-1.,1.1,0))
	await shot("ends")
	await go(0,.75)
	await look(Vector3(0,1.4,-6))
	await shot("aisle")
	await go(0,-2.2)
	await look(Vector3(-.5,1.45,-2.6))
	await wait(.6)
	await shot("shelf")
	await go(0,-5.55,.2)
	await look(r.BOX)
	await use("Look in box 71")
	await wait(2.2)
	await shot("box")
	await until(func():return free_() and r.phase=="shut_in",12.,"empty")
	await look(Vector3(0,1.3,0),1.2)
	await until(func():return r.phase=="thanks",14.,"stops")
	await shot("closed")
	check(r.spill.visible,"boxes came down behind him")
	if args.has("pause"):
		key(KEY_ESCAPE)
		var was:float=r.t
		for i in 20:await process_frame
		check(r.t==was,"Escape holds it")
		key(KEY_ESCAPE)
	await until(func():return r.fell>.12,20.,"it comes down")
	await shot("falling")
	await until(func():return r.phase=="back",20.,"opens again")
	check(r.gap>1.3,"wider than before")
	await shot("fallen")
	await wait(2.2)
	hold(KEY_W,true)
	var pictures:=[-4.95,-4.4,-3.9]
	var pulled:=false
	var to_:float=r.t+45.
	while alive() and r.phase=="back":
		check(r.t<to_,"out from under it")
		r.yaw=lerp_angle(r.yaw,PI-atan2(-r.cam.position.x,1.2),.1)
		r.pitch=lerpf(r.pitch,-.12,.06)
		if not pictures.is_empty() and r.cam.position.z>pictures[0]:
			pictures.pop_front()
			await shot("under%d"%(3-pictures.size()))
		if r.tugged>.12 and not pulled:
			pulled=true
			await shot("pulled")
		if r.cam.position.z>r.FROM+.05 and r.cam.position.z<r.UPTO-.1:check(r.cam.position.y<.5,"on his knees: %.2f"%r.cam.position.y)
		await process_frame
	hold(KEY_W,false)
	check(pulled and r.low==0. and r.eye>1.6,"on his feet again")
	await until(func():return r.phase in ["again","squeeze"],12.,"again")
	await wait(2.4)
	await shot("dark")
	await until(func():return r.phase=="squeeze" and r.side_on>=1.,12.,"sideways")
	await shot("side")
	var z0:float=r.cam.position.z
	hold(KEY_D,true)
	await wait(1.)
	check(absf(r.cam.position.z-z0)<.08,"full lungs don't fit: %.2f"%(r.cam.position.z-z0))
	var n:=0
	while alive() and r.phase=="squeeze":
		hold(KEY_E,true)
		await until(func():return r.lungs<.05 or r.phase!="squeeze",6.,"empty")
		await wait(1.1)
		if n in [1,4]:await shot("out%d"%n)
		hold(KEY_E,false)
		await until(func():return r.lungs>=.98 or r.phase!="squeeze",6.,"full")
		n+=1
		if n in [2,3,4]:await shot("beyond%d"%n)
		if n==3:await look2(-PI*.5-1.0,-.05)
		if n==5:await look2(-PI*.5+.2,.05)
	hold(KEY_D,false)
	print("BREATHS ",n," gap ",r.gap)
	check(n>=3 and n<=16,"breaths: %d"%n)
	await wait(4.)
	await shot("stuck")
	if not r.soft:
		for q in [7.9,9.6,12.18,12.35]:
			await until(func():return r.t-r.since>=q,14.,"the box")
			await shot("box%.1f"%q)
	await until(func():return r.phase=="let_go",18.,"lets go")
	await wait(2.6)
	await shot("opens")
	await until(func():return r.phase=="wide",10.,"room")
	await look(Vector3(0,1.3,-5))
	await wait(1.2)
	await shot("wide")
	await go(-1.45,.85)
	await look(r.DOOR)
	await use("Open the door")
	await wait(3.6)
	await shot("door")
	if not r.soft:
		await wait(4.)
		await shot("lights")
		for q in [10.9,11.3,11.45]:
			await until(func():return r.phase=="end" and r.t-r.since>=q,14.,"the last of it")
			await shot("last%.1f"%q)
	await until(func():return r.exiting>=0. or r.closed,14.,"leaving")

func look2(y:float,p:float):
	for i in 30:
		r.yaw=lerp_angle(r.yaw,y,.12)
		r.pitch=lerpf(r.pitch,p,.12)
		await process_frame

func theatre():
	await until(func():return r.phase=="card",8.,"control")
	await shot("start")
	await look(Vector3(0,.9,-6.))
	await wait(1. if not film else 2.5)
	await shot("seats")
	await go(r.GHOST.x+.02,r.GHOST.z+.80)
	await look(r.CARD)
	await use("Read the card")
	await wait(2.4)
	await shot("card")
	await until(func():return free_() and r.phase=="count",9.,"count")
	await look(Vector3(-4.1,2.,-1.9),1.2)
	await wait(1.6)
	await shot("cues")
	await look(Vector3(0,.9,-6.),1.2)
	if args.has("pause"):
		key(KEY_ESCAPE)
		var was:float=r.t
		for i in 20:await process_frame
		check(r.t==was,"Escape holds it")
		key(KEY_ESCAPE)
	if not r.soft:await nerve()
	await until(func():return r.phase=="creak",24.,"nothing")
	check(r.taken()==2 or r.flinched>0,"two of them: %d"%r.taken())
	await until(func():return r.phase=="trunk",9.,"trunk")
	await wait(2.)
	await go(r.TRUNK.x+.48,r.TRUNK.z+.72,.2)
	await look(r.TRUNK+Vector3(0,.42,0))
	await use("Open the trunk")
	await wait(2.6)
	await shot("lid")
	await wait(2.1)
	await shot("notyet")
	await until(func():return free_() and r.phase=="notice",12.,"trunk shut")
	await look(Vector3(0,.8,-6.),1.2)
	await wait(1.)
	check(r.taken()>=9,"more of them: %d"%r.taken())
	await shot("more")
	await until(func():return r.phase=="rope",12.,"rope")
	await wait(1.8)
	await go(1.0,.95,.25)
	await go(r.ROPE.x-.45,r.ROPE.z-.62,.2)
	await look(r.ROPE)
	await use("Pull the rope")
	await wait(2.2)
	await shot("rope")
	await wait(2.6)
	await shot("wall")
	await until(func():return free_() and r.phase=="dim",10.,"rope done")
	await look(Vector3(0,.8,-6.),1.4)
	await wait(1.)
	await shot("full")
	await until(func():return r.phase=="one",20.,"dark")
	await wait(2.)
	check(r.taken()==53,"all but one: %d"%r.taken())
	await shot("one")
	await go(0,-2.45,.2)
	await look(r._seat_at(r.MINE)+Vector3(0,.5,0))
	await wait(.8)
	await shot("mine")
	await use("Sit down")
	await until(func():return r.phase=="show",9.,"sits")
	await shot("seated")
	if not r.soft:await in_the_seat()
	await wait(4.)
	await look3(PI-1.3,-.35)
	await wait(1.)
	await shot("beside")
	await look3(PI,.02)
	await until(func():return r.t-r.since>21.,60.,"the bell")
	await shot("nothing")
	await until(func():return r.phase=="leave_",12.,"they leave")
	for q in [2.3,3.4,5.0,6.0,9.5,13.,17.5,19.8,20.25,20.35]:
		await until(func():return r.exiting>=0. or r.t-r.since>=q,16.,"leaving")
		if r.exiting>=0.:break
		if q==2.3 or q==5.0:await look3(PI+2.4,-.15)
		elif q==6.0:await look3(PI,.02)
		await shot("leave%.1f"%q)
	await until(func():return r.exiting>=0. or r.closed,16.,"leaving")
	print("STRUCK ",r.shock.struck if is_instance_valid(r) else -1)

## On the cross. "flinch": he whips round the first time. "faint": three times.
func nerve():
	await go(r.CROSS.x,r.CROSS.z,.12)
	await look3(0.,-.02)
	var from:float=r.t
	var times:=3 if args.has("faint") else (1 if args.has("flinch") else 0)
	var kind:=""
	while not r.done_.has("a_bell"):
		check(r.t<from+130.,"he gets through it")
		if r.fainted>=0.:
			await shot("faint")
			await wait(.28)
			if r.fainted<0.:await look3(0.,-.02)
			continue
		if not r.nerve.is_empty() and r.nerve.ev>0. and r.nerve.kind!=kind:
			kind=r.nerve.kind
			await wait(.12)
			await shot(kind)
			if times>0:
				times-=1
				r.yaw+=1.5
				await wait(.3)
				await shot("round")
				check(r.flinched>0,"that was a flinch")
				if r.fainted>=0.:continue
				await wait(.8)
				await look3(0.,-.02)
				kind=""
			else:
				# He looks at it, without hurry. That is allowed.
				await look_slowly(.35 if kind=="bag" else -.25,-.12)
				if kind=="bag":await wait(1.1)
				await shot(kind+"_looked")
				await look_slowly(0.,-.02)
		await process_frame
	check((r.flinched==0)==(not args.has("flinch") and not args.has("faint")),"flinched %d"%r.flinched)
	print("NERVE ",snappedf(r.t-from,.1)," s, flinched ",r.flinched," taken ",r.taken()," dread ",snappedf(r.dread,.01))

func look_slowly(y:float,p:float):
	while is_instance_valid(r) and absf(angle_difference(r.yaw,y))>.02 and r.fainted<0.:
		r.yaw=rotate_toward(r.yaw,y,1.1/30.)
		r.pitch=move_toward(r.pitch,p,.5/30.)
		await process_frame

func in_the_seat():
	var from:float=r.t
	var kind:=""
	while not r.done_.has("b_held"):
		check(r.t<from+90.,"he sits through it")
		if not r.nerve.is_empty() and r.nerve.ev>0. and r.nerve.kind!=kind:
			kind=r.nerve.kind
			await wait(.1)
			await shot("sit_"+kind)
		await process_frame
	print("SAT ",snappedf(r.t-from,.1)," s, flinched ",r.flinched)

func look3(y:float,p:float):
	for i in 40:
		r.yaw=lerp_angle(r.yaw,y,.09)
		r.pitch=lerpf(r.pitch,p,.09)
		await process_frame
