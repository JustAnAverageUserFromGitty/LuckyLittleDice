extends SceneTree
## Plays F002 or F065 from F9 to the dice table with the real keys and prompts.
##   -s tests/hall_fears_play.gd -- F002 [gentle] [shots] [film] [stare] [pause] [speed]
## stare: never looks away from the wall, so the lamp has to do it. pause: Escape in the middle of the hit. film: a person's pace.
var m
var r
var args:=OS.get_cmdline_user_args()
var film:=args.has("film")
var result=null
var n_shot:=0
var hits:=[]
var due:=1                                    # how many hits the room may have

func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	seed(7)
	run()

var ticks:={}
var tick:=0
func _clock():
	var now:=Time.get_ticks_usec()
	if tick>0 and is_instance_valid(r) and not r.closed:
		if not ticks.has(r.phase):ticks[r.phase]=[]
		ticks[r.phase].append((now-tick)/1000.)
	tick=now

func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)

func key(code:Key,down:=true):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	r._input(e)

func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)

func alive()->bool:return is_instance_valid(r) and not r.closed
func free_()->bool:return alive() and r.job.is_empty() and r.scare<0. and r.exiting<0. and (not "found" in r or r.found<0.)
func wait(s:float):
	var to:float=r.t+s
	while alive() and r.t<to:await process_frame

func until(what:Callable,limit:=40.,why:=""):
	var to:float=r.t+limit
	while alive() and not what.call():
		check(r.t<to,"waited too long for "+why+" in "+r.phase)
		await process_frame

func shot(id:String):
	if not args.has("shots"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://fear_%02d_%s.png"%[n_shot,id])
	n_shot+=1

func look(p:Vector3,s:=.9):
	var a:=Vector2(r.yaw,r.pitch)
	var from:float=r.t
	s*=1.25 if film else .6
	while free_() and r.t<from+s:
		var d:Vector3=p-r.cam.position
		var k:=smoothstep(0.,1.,(r.t-from)/s)
		r.yaw=lerp_angle(a.x,atan2(-d.x,-d.z),k)
		r.pitch=lerpf(a.y,atan2(d.y,Vector2(d.x,d.z).length()),k)
		await process_frame

func go(x:float,z:float,near:=.14):
	var late:float=r.t+13.
	while free_() and Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>near and r.t<late:
		var to:=Vector2(x-r.cam.position.x,z-r.cam.position.z)
		var want:=atan2(-to.x,-to.y)
		r.yaw=lerp_angle(r.yaw,want,.10 if film else .2)
		r.pitch=lerpf(r.pitch,-.08,.08)
		hold(KEY_W,absf(angle_difference(r.yaw,want))<.5)
		await process_frame
	hold(KEY_W,false)

func use(words:String):
	await until(func():return r.offered==words or r.prompt_text.text=="E    "+words and r.prompt.modulate.a>.5,20.,words)
	await wait(.5 if film else .2)
	r.offered=words
	key(KEY_E)

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	if args.has("gentle"):m.menus.flashes_ok=false
	if args.has("clean"):m.menus.camera_filter=0          # without the old camera, to hear what it adds
	var before:=var_to_str([m.cur,m.held,m.score,m.target,m.hands,m.rolls,m.round_n,m.runs,m.coins,m.dice])
	m.fears.open_room(args[0],true)
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	if OS.get_cmdline_user_args().has("knobs"):
		var q=load("res://tests/knob_sheet.gd").new()
		q.room=func():return r
		q.every=OS.get_cmdline_user_args().has("every")
		root.add_child(q)
	if args.has("clip"):load("res://tests/clip_watch.gd").new().watch(r)
	check(r!=null,"opens")
	r.done.connect(func(x):result=x)
	while not r.visible:await process_frame
	while r.t<r.controls_at+.1:await process_frame
	if args.has("speed"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		process_frame.connect(_clock)
	if args[0]=="F002":await shadows()
	else:
		if not gentle_():due=2                 # the wall, where his ear was, and the end
		await wall()
	var log_:Array=r.log_lines.duplicate() if is_instance_valid(r) else []
	var struck:int=r.shock.struck
	if args[0]=="F065":check(r.listening and str(r.hung[0].n.get_node("Print").material_override.albedo_texture.resource_path).ends_with("choir_shut.jpg"),"the choir has shut its mouths while he looked away")
	print("LOG ",log_)
	while is_instance_valid(r) and not r.closed:await process_frame
	for i in 5:await process_frame
	check(result=="completed","finished: %s"%[result])
	check(struck==due,"hits: %d, should be %d"%[struck,due])
	check(before==var_to_str([m.cur,m.held,m.score,m.target,m.hands,m.rolls,m.round_n,m.runs,m.coins,m.dice]),"the table is as it was")
	check(AudioServer.get_bus_index("Fx")>0 and absf(m.sfx.duck-1.)<.01,"the sound is given back")
	for k in ticks:
		var a:Array=ticks[k]
		a.sort()
		print("SPEED %-8s frames %5d  middle %.1f ms  slowest 1%% %.1f ms  worst %.1f ms"%[k,a.size(),a[a.size()/2],a[int(a.size()*.99)],a[-1]])
	print("PASS ",args)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func gentle_()->bool:return args.has("gentle")
func ending(marks:Array):
	await until(func():return r.scare>=0.,30.,"the end")
	for q in marks:
		await until(func():return r.scare>=q[0],20.,"mark")
		if args.has("pause") and q[1]=="hit":
			key(KEY_ESCAPE)
			check(r.room_paused,"Escape works in the middle of it")
			var was:float=r.scare
			for i in 20:await process_frame
			check(r.scare==was,"and holds it")
			key(KEY_ESCAPE)
		await shot(q[1])
	await until(func():return r.exiting>=0.,20.,"leaving")

## His own shadow, and what comes for it. "stand": he stays in the light the first time, to see what happens.
func hunted():
	if not args.has("stare"):
		await look(Vector3(-2.4,1.2,2.),.8)
		await wait(1.1)
		await look(Vector3(.2,1.4,-3),.9)
	await until(func():return r.phase=="hunt",20.,"it turns to his")
	await shot("hunt")
	if args.has("stand"):
		await go(r.CORD_AT.x,r.CORD_AT.z+.5)
		await look(Vector3(0,1.5,-3))
		var from:float=r.t
		while r.taken<0.:
			check(r.t<from+25.,"it gets him")
			if fposmod(r.t-from,.9)<.04:await shot("comes")
			await process_frame
		print("TAKEN after ",snappedf(r.t-from,.1))
		for i in 4:
			await wait(.35)
			await shot("taken%d"%i)
		await until(func():return r.taken<0.,6.,"let go")
		check(r.shadowless(),"beside the light")
		await wait(1.6)
		await look(Vector3(0,1.5,-3))
		await shot("after")
		due+=1
	await go(r.CORD_AT.x-.02,r.CORD_AT.z+.5)
	await look(r.CORD_AT,.5)
	await use("Pull the cord")
	await until(free_,8.,"his hand back")
	print("PULLED ",snappedf(r.sx,.01)," mine ",snappedf(r.on_wall(r.cam.position),.01)," arms ",snappedf(r.arms_up,.01))
	await shot("pulled")
	await go(-1.75,.95)
	check(r.shadowless() and r.taken<0.,"out of its reach")
	await look(Vector3(-.5,1.5,-3))
	for i in 3:
		await wait(.6)
		await shot("edge%d"%i)
	await until(func():return r.slides,20.,"the lamp, by itself")
	await wait(.6)
	await shot("slides")
	await wait(1.)
	await go(r.CORD_AT.x-.02,r.CORD_AT.z+.5)
	await look(r.CORD_AT,.5)
	await shot("second")
	await use("Pull the cord")
	await until(func():return r.phase=="dark",8.,"dark")
	check(r.takes==(1 if args.has("stand") else 0),"nothing else got him: %d"%r.takes)

func shadows():
	await wait(4. if film else 1.)
	await look(Vector3(0,1.3,-3))
	await shot("start")
	await wait(4.5 if film else .2)
	for i in 2:
		await go(r.stand.position.x+.55,1.35)
		await use("Slide the lamp")
		await wait(1.6)
		if i==0:await shot("slide")
		await until(free_,9.,"his hand back")
	await go(1.3,.2)
	await look(Vector3(0,1.3,-3))
	await shot("fits")
	await wait(4. if film else .5)
	await go(r.MARK.x,r.MARK.z)
	await look(Vector3(.2,1.35,-3))
	await until(func():return r.phase=="fits",12.,"standing in it")
	await wait(1.)
	await shot("mine")
	await until(func():return r.t-r.since>6.6,12.,"the noise")
	if not args.has("stare"):
		await look(Vector3(2.5,1.1,1.2))
		await wait(.9)
	await until(func():return r.phase=="with",16.,"it")
	await look(Vector3(1.,1.4,-3),.8)
	await wait(2.4)
	await shot("there")
	if not gentle_():await hunted()
	else:for i in 3:
		if not args.has("stare"):
			await look(Vector3(-2.4,1.2,2.),.8)
			await wait(1.1)
			await look(Vector3(.2,1.4,-3),.9)
		else:await until(func():return r.stage>i,16.,"nearer")
		await wait(2.6 if film or i==2 else 1.2)
		await shot("stage%d"%(i+1))
	if gentle_():
		check(r.stage==3,"it is behind him")
		await wait(3.5)
		await shot("hand")
		await go(r.CORD_AT.x,r.CORD_AT.z+.45)
		await look(r.CORD_AT)
		await use("Pull the cord")
		await wait(1.5)
		await shot("pull")
	await until(func():return r.phase=="dark",5.,"dark")
	await wait(1.4)
	await shot("dark")
	await until(func():return r.phase=="again",20.,"again")
	await go(r.CORD_AT.x,r.CORD_AT.z+.45)
	await look(r.CORD_AT)
	await use("Pull the cord")
	if gentle_():
		await until(free_,8.,"his hand back")
		await wait(1.6 if film else .2)
		await use("Pull the cord")
	await ending([[4.2,"walkin"],[7.5,"standing"],[10.6,"nothing"]]+([] if gentle_() else [[11.5,"hit"],[11.62,"leap"]]))

## "later": straight to the dark, with a rhythm of three. For looking at whoever has got up.
func later():
	due=2
	r.beat.assign([0.,.36,.95])
	r.round_=3
	r.shock.struck=1
	r.listening=true
	r.hung[0].n.get_node("Print").material_override=r.Walls.paper("choir_shut.jpg")
	r._cloth(1.)
	r.lights.lamp.to=0.
	r.lights.lamp.on=0.
	r.lights.blue.to=.45
	r.lights.night.to=.62
	r.to("dark")
	await go(-2.75,1.10,.2)
	await look(r.LAMP)
	await use("Turn on the lamp")
	if args.has("eyes"):return await eyes()
	await quietly()
	await ending([[1.95,"stands"],[3.0,"out"],[3.92,"hit"],[4.0,"hit2"]])

## Where it is and what he sees of it, twice a second. He stands by the bed; with "throw" something falls into the other corner.
func eyes():
	var from:float=r.t
	for i in 46:
		if not alive() or r.found>=0.:break
		await wait(.5)
		if r.it.up and i>9:
			var d:Vector3=r.it.at+Vector3(0,1.15,0)-r.cam.position
			await look(r.it.at+Vector3(0,1.15,0),.2)
		if args.has("throw") and i in [22,34]:
			await until(func():return r.t>r.knocks_to and r.t<r.knocks_at-1.5,20.,"silence")
			r.hears([Vector3(-1.2,.1,3.1),Vector3(-1.9,.1,1.2)][i/34],3.)
		if args.has("step") and i>22 and i%2==0:r._makes(.34)
		print("IT %.1f at (%.2f,%.2f) gap %.2f pace %.2f ear %.2f heard %.2f goal %s"%[r.t-from,r.it.at.x,r.it.at.z,r.it.gap(),r.it.pace,r.it.ear,r.heard,r.it.goal])
		await shot("eyes%02d"%i)
	for i in 14:
		if r.found<0.:break
		await shot("got%02d_%d"%[i,int(r.found*100)])
		await wait(.10)
	print("PASS eyes")
	quit()

func wall():
	if args.has("later"):return await later()
	await look(r.SPOT)
	await wait(4.5)
	await shot("start")
	await until(func():return r.phase=="wall",12.,"the first knocks")
	await go(r.SPOT.x+.05,r.SPOT.z+.62)
	await look(r.SPOT)
	for i in 3:
		await until(func():return r.phase=="wall",16.,"round %d"%i)
		await wait(1. if film else .3)
		var gaps:Array=[[.34,.34],[.30,.26,.62],[]][i]
		await use("Knock")
		await wait(.14)
		if i!=1:await shot("knock%d"%i)
		if i<2:check(r.raps.size()==1,"a press is a knock")
		for g in gaps:
			await wait(g-(.14 if g==gaps[0] else 0.))
			await use_now()
		await until(func():return r.phase=="waiting",5.,"the answer")
		if i<2:check(r.beat.size()==gaps.size()+1,"it has his number: %d"%r.beat.size())
	await until(func():return r.phase=="lean_in",10.,"lean in")
	await wait(1.)
	await look(r.SPOT)
	await use("Put your ear to the wall")
	await wait(4.)
	await shot("ear")
	await until(func():return r.phase=="shape",16.,"pulls away")
	await wait(1.2 if film else .4)
	await look(r.BED,1.)
	await wait(2.)
	await shot("bed")
	await wait(3. if film else .5)
	await go(-1.98,1.1,.2)
	await go(-2.75,1.10,.15)
	await look(Vector3(-2.95,.6,1.8))
	await use("Lift the cover")
	await wait(1.75)
	await shot("lift")
	await until(free_,6.,"his hand back")
	await wait(.6)
	await shot("empty")
	await until(func():return r.phase=="dark",8.,"dark")
	await wait(1.)
	await shot("dark")
	await wait(9.6)
	await go(-2.75,1.10,.2)
	await look(r.LAMP)
	await use("Turn on the lamp")
	if not r.soft:await quietly()
	await ending([[1.2,"lamp"],[1.95,"stands"],[2.40,"looks"],[3.0,"out"],[3.92,"hit"],[4.0,"hit2"]] if not r.soft else [[2.4,"empty_bed"],[4.0,"fades"]])

## The plug by the door and back again. He goes while it knocks and stands when it doesn't. "stand": the first time he doesn't care.
func quietly():
	check(r.tried and r.scare<0.,"the lamp is dead")
	await wait(1.)
	await shot("dead")
	if args.has("stand"):
		var from:float=r.t
		await until(func():return r.knocks_n>0 and r.t>r.knocks_to,20.,"silence")
		var side:=1.
		while r.found<0.:
			check(r.t<from+60.,"it hears him")
			side=-side
			await go(-2.0+side*.7,1.05,.2)
		print("FOUND after ",snappedf(r.t-from,.1)," s")
		await wait(1.2)
		for i in 4:
			await shot("found%d"%i)
			await wait(.16)
		await until(func():return r.found<0.,9.,"let go")
		await wait(.8)
		await shot("woke")
	for p in [Vector2(-2.05,1.02),Vector2(-1.80,2.05),Vector2(-1.75,3.7),Vector2(-1.55,6.0)]:await quiet_go(p.x,p.y)
	await look(r.SOCKET)
	await shot("socket")
	await use("Put the plug back in")
	for i in 8:
		await wait(.42)
		await shot("plug%d"%i)
	await until(free_,9.,"his hand back")
	for i in 7:
		if r.found>=0.:break
		await look(r.it.at+Vector3(0,1.3,0),.25)
		await wait(.35)
		print("BY %.1f gap %.2f sniff %.1f heard %.2f"%[r.t,r.it.gap(),r.t-r.it.sniffs,r.heard])
		await shot("by%d"%i)
	check(r.plugged,"it is in")
	print("HEARD ",snappedf(r.heard,.01)," knocks ",r.knocks_n," found ",r.held_n)
	for p in [Vector2(-1.65,3.6),Vector2(-1.80,2.05),Vector2(-2.05,1.02),Vector2(-2.85,1.06)]:await quiet_go(p.x,p.y)
	print("BACK ",snappedf(r.heard,.01)," knocks ",r.knocks_n," found ",r.held_n)
	check(r.held_n==(1 if args.has("stand") else 0),"it did not find him again: %d"%r.held_n)
	await look(r.LAMP)
	await use("Turn on the lamp")

func quiet_go(x:float,z:float):
	var late:float=r.t+60.
	while free_() and Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>.18:
		check(r.t<late,"gets there")
		var to:=Vector2(x-r.cam.position.x,z-r.cam.position.z)
		var want:=atan2(-to.x,-to.y)
		r.yaw=lerp_angle(r.yaw,want,.14)
		r.pitch=lerpf(r.pitch,-.12,.08)
		hold(KEY_W,absf(angle_difference(r.yaw,want))<.4 and r.t<r.knocks_to-.12)
		await process_frame
	hold(KEY_W,false)

func use_now():
	r.offered="Knock"
	key(KEY_E)
