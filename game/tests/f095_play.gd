extends "res://tests/f042_play.gd"
## The house at night, from the moment the frames hang in the bedroom.
##   -s tests/f095_play.gd -- play [shots] [slow] [late] [door]      the hunt with the real keys and prompts
## slow: he stands still with the mirror until it has him. late: he never touches a glass. door: only the front door and the end
func _init():
	ROOM_="F095"
	super()

func pictures():pass

func until(what:Callable,limit:=40.,why:=""):
	var from:float=r.t
	while is_instance_valid(r) and result==null and not what.call():
		if r.t-from>limit:
			print("FAIL waited for ",why,"  act ",r.act," hunt ",r.hunt.state," locks ",r.hunt.locks," offered ",r.offered," held ",r.held_glass," at ",r.cam.position," yaw ",snappedf(r.yaw,.1)," it ",r.hunt.it," ",r.log_lines.slice(-6))
			quit(1)
			await create_timer(9.).timeout
		await process_frame

func press(words:String,limit:=9.):
	await until(func():return r.offered==words,limit,words)
	key(KEY_E)

func turn(p:Vector3,s:=.6):
	var d:Vector3=p-r.cam.position
	var y0:float=r.yaw
	var q0:float=r.pitch
	var n:=int(s*30.)
	for i in n:
		var k:=smoothstep(0.,1.,(i+1.)/n)
		r.yaw=lerp_angle(y0,atan2(-d.x,-d.z),k)
		r.pitch=lerpf(q0,atan2(d.y,Vector2(d.x,d.z).length()),k)
		await process_frame

func walk_to(p:Vector3,near:=.15):
	var n:=0
	while Vector2(p.x-r.cam.position.x,p.z-r.cam.position.z).length()>near and n<300 and r.act=="":
		n+=1
		var d:Vector3=p-r.cam.position
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.2)
		r.pitch=lerpf(r.pitch,-.05,.1)
		hold(KEY_W,absf(angle_difference(r.yaw,atan2(-d.x,-d.z)))<.7)
		await process_frame
		if args.has("shots") and n%24==0 and r.held_glass.to>0.:await shot("walk%d"%int(r.t*10.))
	hold(KEY_W,false)

func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)

func play():
	await until(func():return r.t>.6 and r.act=="wake",15,"he wakes")
	r.finish_act()
	r.controls_at=0.
	r.veil.modulate.a=0.
	r.lid.hide()
	r._throw(1.)
	r.lights.lamp.to=1.
	for n in r.OTHERS:r.glasses[n].told=true
	r.held_glass={"where":"table","u":0.,"to":0.,"grab":0.}
	r.to_stage(r.CROWD)
	r.title_out=0.
	if not args.has("door"):
		put(Vector3(-1.5,1.56,1.0),Vector3(-4,1.2,3))
		await wait(1.2)
		put(Vector3(-2.1,1.56,1.4),Vector3(-1.4,1.4,3.6))
		await wait(1.)
		put(Vector3(-2.1,1.56,1.4),Vector3(-4,1.2,2))
		await until(func():return r.crowd_at>=0.,18,"all of them hang there")
		var g:Node3D=r.glasses[r.wrong].glass
		if not args.has("late"):
			var n:=g.global_basis.z
			put(Vector3(g.global_position.x,1.56,g.global_position.z)+n*.85,Vector3(g.global_position.x,1.5,g.global_position.z))
			await wait(.5)
			await shot("found")
			await press("Touch the glass")
			if r.soft:
				# Gentle: nobody comes out. They only meet.
				var said:Array=[]
				while result==null:
					if is_instance_valid(r) and not r.closed:
						said=r.log_lines.slice(-4)
						if r.stage==r.HUNT:
							print("FAIL nothing may hunt him in the gentle version")
							quit(1)
							return
					await process_frame
				print("LOG ",said," ",result)
				print("PASS f095 gentle")
				quit(0)
				return
		await until(func():return r.stage==r.HUNT,45,"it is out")
		for i in 14:
			await wait(.33)
			await shot("out%02d"%i)
		await until(func():return r.hunt.state=="follow",6,"it is behind him")
		await turn(Vector3(-.6,1.3,.92))
		await walk_to(Vector3(-.9,0,.92))
		await walk_to(Vector3(.3,0,.60))
		await walk_to(Vector3(1.5,0,.25),.25)
	else:
		put(Vector3(1.5,1.56,.25),Vector3(2.66,.42,-.24))
		r.stage=r.HUNT
		r.hunt.to("follow")
		r.hunt.it=Vector3(.2,0,.9)
		for n in r.glasses:r.glasses[n].show="him"
	await turn(r._rest_at().origin)
	await press("Pick up the mirror")
	await until(func():return r.held_glass.u>=1. and r.act=="",6,"he has it")
	await turn(Vector3(.9,1.4,.6))
	for i in 3:
		await wait(.25)
		await shot("mirror%d"%i)
	if args.has("slow"):
		await until(func():return r.act=="has",20,"it has him")
		for i in 9:
			await wait(.22)
			await shot("has%d"%i)
		await until(func():return r.act=="",4,"he is let go")
	await walk_to(Vector3(1.2,0,.6),.2)
	await walk_to(Vector3(.1,0,.75),.2)
	await walk_to(Vector3(-.12,0,3.6),.25)
	await shot("hall_long")
	await walk_to(Vector3(-.05,0,6.4),.25)
	await turn(r.hunt.PANE)
	await until(func():return r.hunt.state=="door",6,"at the door")
	for i in 3:
		await press(r.hunt.NAMES[i])
		for k in 5:
			await wait(.4)
			await shot("lock%d%d"%[i,k])
		await until(func():return r.hunt.locks>i,8,"lock %d"%i)
	for i in 30:
		await wait(.18 if i>22 or i<10 else .28)
		await shot("taken%02d_%d"%[i,int((r.t-r.act_at)*100)])
	await until(func():return r.act=="inside",8,"inside")
	var log_:Array=r.log_lines.slice(-12)
	for i in 26:
		if result!=null:break
		await wait(.52)
		if result!=null or not is_instance_valid(r) or r.closed:break
		await shot("inside%02d"%i)
	while result==null:await process_frame
	print("LOG ",log_)
	print("PASS f095")
	quit(0)
