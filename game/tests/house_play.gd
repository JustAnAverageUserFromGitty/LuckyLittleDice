extends SceneTree
## Plays Spectrophobia from the bed to the cut, with the real keys and prompts.
##   -s tests/house_play.gd -- [gentle] [film] [shots] [wrong] [stare] [odd] [to STAGE]
## wrong: touches honest mirrors first. stare: never touches, only looks. odd: pauses in the middle of things. film: a person's pace.
## to: stop when that stage is reached (gone, house, crowd). Checks what is honest, what isn't, and that the dice are as he left them.
var m
var r
var args:=OS.get_cmdline_user_args()
var film:=false
var result:=""
var n_shot:=0

func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		print("Needs a disposable profile.")
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	film=args.has("film")
	seed(7)
	call_deferred("run")

func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)

func board()->String:return var_to_str([m.cur,m.held,m.score,m.target,m.hands,m.rolls,m.round_n,m.runs,m.coins,m.dice])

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

func wait(s:float):
	var to:float=r.t+s
	while alive() and r.t<to:await process_frame

func shot(id:String):
	if not args.has("shots"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://house_%02d_%s.png"%[n_shot,id])
	n_shot+=1

func look(p:Vector3,s:=.9):
	var a:=Vector2(r.yaw,r.pitch)
	var from:float=r.t
	s*=1.3 if film else .6
	while alive() and r.t<from+s and r.act=="" and r.job.is_empty():
		var d:Vector3=p-r.cam.position
		var k:=smoothstep(0.,1.,(r.t-from)/s)
		r.yaw=lerp_angle(a.x,atan2(-d.x,-d.z),k)
		r.pitch=lerpf(a.y,atan2(d.y,Vector2(d.x,d.z).length()),k)
		await process_frame

func go(x:float,z:float,near:=.12,eyes:=Vector3.INF):
	var tries:=0
	while alive() and r.act=="" and Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>near and tries<500:
		var to:=Vector2(x-r.cam.position.x,z-r.cam.position.z)
		var want:=atan2(-to.x,-to.y)
		r.yaw=lerp_angle(r.yaw,want,.10 if film else .2)
		r.pitch=lerpf(r.pitch,-.08,.08)
		hold(KEY_W,absf(angle_difference(r.yaw,want))<.5)
		tries+=1
		await process_frame
	hold(KEY_W,false)
	check(tries<500,"could walk to %s %s, stuck at %s"%[x,z,r.cam.position if alive() else Vector3.ZERO])

func press(words:String,limit:=7.):
	var to:float=r.t+limit
	while r.offered!=words and r.t<to:await process_frame
	check(r.offered==words,"prompt '%s', got '%s' in stage %d at %s looking %s"%[words,r.offered,r.stage,r.cam.position,-r.cam.global_basis.z])
	if film:await wait(.5)
	key(KEY_E)
	await process_frame

func idle():
	while alive() and r.stage!=r.CLIMAX and not (r.act=="" and r.job.is_empty()):await process_frame

func pause_here():
	if not args.has("odd"):return
	var was:=[r.t,r.cam.position,r.stage,r.act]
	key(KEY_ESCAPE)
	for i in 8:await process_frame
	check(r.room_paused and was==[r.t,r.cam.position,r.stage,r.act],"Escape stops everything")
	key(KEY_ESCAPE)
	await process_frame

## What is his double doing in this glass, against what he is doing himself? Distance between where it stands and where he stands.
func apart(n:String,kind:="him")->float:
	var him=r.glasses[n][kind]
	return Vector2(him.global_position.x-r.cam.global_position.x,him.global_position.z-r.cam.global_position.z).length()

func spot(n:String,x:=0.,z:=.0)->Vector3:return r.glasses[n].glass.global_transform*Vector3(x,0,z)

## Nothing strange may exist on this side: the player's own camera must never be able to draw a double.
func nothing_here():
	for n in r.glasses:
		for kind in ["him","blank","shade"]:
			var him=r.glasses[n].get(kind)
			if him==null:continue
			for part in him.find_children("*","VisualInstance3D",true,false):check(part.layers&r.cam.cull_mask==0,"%s %s can't be seen in the room"%[n,kind])

func run():
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cur=[3,2,1,4,0]
	m.held=[false,true,false,false,true]
	m.refresh()
	if film:await create_timer(2.).timeout
	var before:=board()
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("F095",true),"opens")
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	if OS.get_cmdline_user_args().has("knobs"):
		var q=load("res://tests/knob_sheet.gd").new()
		q.room=func():return r
		q.every=OS.get_cmdline_user_args().has("every")
		root.add_child(q)
	if args.has("clip"):load("res://tests/clip_watch.gd").new().watch(r)
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	check(r.soft==gentle,"gentle")
	await play_house(before)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func play_house(before:String):
	if args.has("still"):
		await stills()
		return
	if args.has("crowd"):
		await skip_to_house()
		r.cam.position=Vector3(-1.35,r.eye,1.35)
		r.held_glass={"where":"table","u":0.,"to":0.,"grab":0.}
		for n in r.OTHERS:r._tell(n)
		await wait(.4)
		await in_the_bedroom(before)
		return
	if args.has("later"):await skip_to_house()
	elif await morning():return
	await wait(1. if film else .2)
	# Out, and the broken one at the end of the hall.
	await go(-1.8,-1.2)
	await go(-1.75,-.55)            # round the open door
	await go(-.1,-.50)
	await go(0.,-1.35)
	await look(Vector3(0,1.48,-2.6))
	await told("crack",1.)
	# The photographs, on the way: honest.
	await go(-.1,-1.1)
	await look(Vector3(.58,1.5,-1.35))
	await wait(.8)
	await shot("photos")
	await go(0.,.3)
	await go(1.3,.60)
	await go(1.35,-1.3)
	await look(Vector3(2.6,1.3,-2.4))
	await shot("living")
	await go(2.6,-1.15)
	await look(Vector3(2.6,1.45,-2.4))
	# Sway in front of the television, so being late can be seen.
	for k in 4:
		var side:Key=[KEY_A,KEY_D,KEY_D,KEY_A][k]
		hold(side,true)
		await wait(.4)
		hold(side,false)
		if k==1:await shot("tv")
		await wait(.5)
	await told("tv",.1)
	await go(1.45,-1.1)
	await go(1.45,.4)
	await look(Vector3(2.66,.45,-.24))
	await go(2.1,.45)
	await look(Vector3(2.66,.45,-.24))
	await press("Pick up the mirror")
	await wait(1.)
	await shot("take2")
	await idle()
	await wait(1.7)
	await shot("hand_wrong")
	await wait(1.7 if not film else 2.6)
	await press("Put it down")
	await idle()
	check(r.glasses.hand.told,"the hand mirror was seen")
	await go(3.85,.55)
	await look(Vector3(5.05,1.5,.6))
	await wait(1.9)
	await shot("window")
	await told("window",.6)
	await look(Vector3(1.,1.3,.6),.7)
	await shot("behind")
	check(not r.glasses.window.shade_on,"nobody behind him")
	await go(1.3,.60)
	await go(0.,.85)
	await go(-1.15,.92)
	await go(-1.35,1.40)
	# Up to the standing mirror, and stop: the other one hasn't finished walking.
	for k in 3:
		if r.glasses.cheval.told:break
		await look(Vector3(-2.0,1.3,3.46),.5)
		hold(KEY_W if k!=1 else KEY_S,true)
		await wait(.8)
		hold(KEY_W if k!=1 else KEY_S,false)
		for i in 3:
			await wait(.5)
			await shot("cheval")
		if r.glasses.cheval.has("run"):await wait(2.3)
	check(r.glasses.cheval.told,"the standing mirror overran, %s"%[r.glasses.cheval.get("pace")])
	await wait(.3)
	await in_the_bedroom(before)

func in_the_bedroom(before:String):
	check(r.stage==r.CROWD,"all five, so the bedroom fills up")
	if stop_at("crowd"):return
	# Look round until they are all there.
	for p in [Vector3(-2.,1.4,.3),Vector3(-.7,1.4,2.3),Vector3(-2.4,1.3,3.9),Vector3(-4.4,1.4,3.4),Vector3(-2.,1.4,.3),Vector3(-.7,1.4,2.3)]:
		if r.crowd_at>=0.:break
		await look(p,.8)
		await wait(.5)
		await shot("crowd")
	while r.crowd_at<0. and r.t-r.since<30.:await process_frame
	check(r.crowd_at>=0.,"they are all here")
	await wait(2.2)
	for n in r.CROWDS:
		if n==r.wrong:continue
		if film or args.has("shots"):
			await before(n)
			await wait(.5)
			await shot("honest_"+n)
			check(apart(n)<.02,"%s is honest"%n)
	if args.has("wrong"):
		var tried:=0
		for n in ["small","wide","tall","old","oval"]:
			if n==r.wrong or tried>=3:continue
			tried+=1
			await before(n)
			await press("Touch the glass")
			await wait(1.5)
			await shot("not_"+n)
			await idle()
			await wait(1.4)
			check(r.stage==r.CROWD and r.tries==tried,"not that one: %d"%r.tries)
	await before(r.wrong)
	await wait(1.6)
	await shot("other")
	check(apart(r.wrong)>.04,"it stands where it likes: %.2f"%apart(r.wrong))
	if not r.soft and not args.has("stare"):await three_times()
	if not args.has("stare"):
		if r.stage==r.CROWD:await press("Touch the glass")
		check(r.target==r.wrong,"that one: %s, not %s"%[r.wrong,r.target])
	else:
		if args.has("cheval"):r.wrong="cheval"
		# Never touches one, only looks into the right one until it has had enough of him, three times.
		var end_:float=r.t+75.
		while alive() and r.stage==r.CROWD:
			var g_:Node3D=r.glasses[r.wrong].glass
			check(r.t<end_,"staring is enough: round %d inside %s stared %.1f at %s, he stands %s, %.2f before it, on %s, sees it %.2f"%[r.rounds,r.inside,r.stared,r.wrong,r.cam.position,r._before(r.wrong),g_.on,(g_.global_position-r.cam.global_position).normalized().dot(-r.cam.global_basis.z)])
			var n:String=r.wrong
			await before(n)
			var to:float=r.t+9.
			while alive() and r.stage==r.CROWD and r.wrong==n and r.t<to:await process_frame
			if alive() and r.stage==r.CROWD:await idle()
	var by:float=r.t+20.
	while r.stage==r.CROWD:
		check(r.t<by,"the last one lets him in: target %s wrong %s inside %s"%[r.target,r.wrong,r.inside])
		await process_frame
	check(r.stage==r.CLIMAX,"it has him")
	var slow:float=r._slow()
	for at in [1.5,3.6,5.9,6.5,7.0,7.2,7.35,7.5,7.6,7.7,7.8]:
		while alive() and r.act=="face_it" and r.t-r.act_at<at*slow:await process_frame
		if not alive() or r.act!="face_it":break
		await shot("climax_%03d"%int(at*100))
		if at==5.9:await pause_here()
	while is_instance_valid(r) and result=="":await process_frame
	check(result=="true" or result=="completed","comes back: "+result)
	for i in 6:await process_frame
	check(board()==before,"the dice are exactly as he left them\n%s\n%s"%[before,board()])
	check(m.process_mode!=Node.PROCESS_MODE_DISABLED,"the table is alive again")
	await shot("table")
	print("PASS house ",args)
	if film:await create_timer(2.5).timeout

## Twice it goes to another glass. "slowly": he waits until it has learnt enough, and has to find his way out again.
func three_times():
	if args.has("slowly"):
		await go(-1.7,2.0)
		var to:float=r.t+40.
		while not r.inside:
			check(r.t<to,"it changes places with him")
			await process_frame
		await wait(1.2)
		await shot("inside")
		check(r.picture_.flip_h,"the wrong way round")
		await before("cheval" if r.wrong!="cheval" else "tall")
		await wait(.6)
		await shot("inside_empty")
		await wait(5.)
		await before(r.wrong)
		await wait(.4)
		await shot("inside_him")
		var was:String=r.wrong
		await press("Touch the glass")
		while r.inside:await process_frame
		await wait(.6)
		check(not r.picture_.flip_h and r.wrong!=was and r.rounds==0,"the right way round again")
		await shot("outside")
		await idle()
		await before(r.wrong)
	var end_:float=r.t+60.
	while r.rounds<2:
		check(r.t<end_,"finds it twice: round %d inside %s"%[r.rounds,r.inside])
		var i:int=r.rounds
		var was:String=r.wrong
		var in_:bool=r.inside
		await before(was)
		if r.wrong==was:await press("Touch the glass")
		if r.wrong==was:check(r.target==was,"that one: %s, not %s"%[was,r.target])
		var by:float=r.t+9.
		while r.wrong==was:
			check(r.t<by,"it lets go: round %d inside %s"%[r.rounds,r.inside])
			await process_frame
		if in_:                          # that was only the way out
			await idle()
			continue
		check(r.rounds==i+1 and r.glasses[was].has("gone"),"it has gone to another one")
		await wait(.35)
		await shot("broken%d"%i)
		await idle()
		await wait(.8)
		await before(r.wrong)
		if i==0:
			hold(KEY_D,true)
			await wait(.35)
			hold(KEY_D,false)
		await wait(.4)
		await shot("round%d"%(i+2))
		if not r.inside:check(apart(r.wrong)>.04,"not quite him: %.2f"%apart(r.wrong))
	check(r.stage==r.CROWD,"once more")
	print("ROUNDS ",r.rounds," inside ",r.drawn," aware ",snappedf(r.awareness,.01))

## From the bed to his own hands on a face that isn't there. True: the test ends here.
func morning()->bool:
	for at in [5.,6.6,9.6,11.2,12.2,13.6,15.6,18.8]:
		while r.act=="wake" and r.t-r.act_at<at:await process_frame
		await shot("wake_%02d"%int(at))
		if at==11.2:await pause_here()
	await idle()
	check(r.stage==r.WALK,"he is up")
	nothing_here()
	await shot("bedroom")
	await look(Vector3(-2.2,1.0,3.5))
	if film:await wait(.8)
	await go(-1.15,.95)
	await go(0.,.92)
	await shot("hall")
	await look(Vector3(0,1.4,-2.5))
	if film:await wait(.8)
	await go(0.,-.45)
	await go(-1.15,-.50)
	await look(r.CORD)
	await press("Pull the cord")
	await wait(1.1)
	await shot("cord")
	await idle()
	await go(-1.9,-1.62)
	await look(Vector3(-1.9,1.52,-2.6))
	await wait(1.6 if film else .3)
	await shot("mirror")
	check(apart("bath")<.02,"the mirror is honest: %.3f"%apart("bath"))
	await wash(false)
	check(r.stage==r.WASHED and r.glasses.bath.show=="him","still there after the first wash")
	await look(Vector3(-1.9,1.56,-2.6))
	await press("Lean closer")
	await wait(2.6)
	await shot("lean")
	check(apart("bath")<.02,"and close to")
	await idle()
	await look(Vector3(-1.9,1.3,-2.6))
	await press("Wash it again")
	await wash(true)
	check(r.stage==r.GONE and r.glasses.bath.show=="none","gone")
	await shot("gone")
	await wait(3.4)
	if stop_at("gone"):return true
	await look(Vector3(-2.66,.85,-2.33))
	await press("Pick up the mirror")
	await wait(.9)
	await shot("take")
	await idle()
	while r.held_glass.u<1.:await process_frame
	await wait(1.2)
	await shot("hand_none")
	await wait(1.8 if not film else 2.6)
	await press("Put it down")
	await idle()
	await look(Vector3(-1.9,1.52,-2.6))
	await go(-1.9,-1.75) if Vector2(r.cam.position.x+1.9,r.cam.position.z+1.75).length()>.3 else null
	await look(Vector3(-1.9,1.56,-2.6))
	await wait(.4)
	check(r.stage==r.FACELESS,"somebody is back, stage %d"%r.stage)
	await wait(1.6)
	await shot("faceless")
	if r.act=="":await press("Touch your face")
	for s in [1.5,1.2,1.2,1.6]:
		await wait(s)
		await shot("touch")
	await pause_here()
	await idle()
	check(r.stage==r.HOUSE,"the rest of the house")
	if stop_at("house"):return true
	return false

func skip_to_house():
	r.act_at-=21.
	while r.act!="":await process_frame
	r.thrown=1.
	r._throw(1.)
	r.switch("lamp",true)
	r.switch("bath",true)
	r.cam.position=Vector3(-1.9,r.eye,-1.8)
	for n in r.glasses:r.glasses[n].seen=0.
	r.to_stage(r.HOUSE)
	await wait(1.3)

## still name:x,z,yaw,pitch[:stage] ...   pictures from any spot, at once, without playing
func stills():
	r.act_at-=21.
	while r.t<5.2:await process_frame
	r.thrown=1.
	r._throw(1.)
	r.switch("lamp",true)
	r.switch("bath",true)
	for a in args.slice(args.find("still")+1):
		if not ":" in a:continue
		var q:PackedStringArray=a.split(":")
		var v:=q[1].split_floats(",")
		if q.size()>2:r.to_stage(int(q[2]))
		r.cam.position=Vector3(v[0],r.eye,v[1])
		r.yaw=v[2]
		r.pitch=v[3]
		await wait(1.5)
		await shot(q[0])
	print("PASS stills")
	quit()

func stop_at(what:String)->bool:
	var i:=args.find("to")
	if i<0 or args[i+1]!=what:return false
	print("PASS house up to ",what)
	quit()
	return true

func wash(again:bool):
	if not again:await press("Wash your face")
	for at in ([1.6,3.3,4.9,7.2,10.0] if not again else [3.3,9.4]):
		while r.act=="wash" and r.t-r.act_at<at:await process_frame
		await shot("wash%d_%02d"%[int(again),int(at*10)])
		if at==4.9:await pause_here()
	await idle()

func told(n:String,settle:float):
	await wait(settle)
	var to:float=r.t+9.
	while not r.glasses[n].told and r.t<to:
		r.yaw+=.0006*sin(r.t*2.)
		await process_frame
	await shot("told_"+n)
	check(r.glasses[n].told,"%s was seen, %.1f"%[n,r.glasses[n].seen])

## Walk to a mirror in the bedroom, round the bed and the dresser, and face it.
func before(n:String):
	var g:Node3D=r.glasses[n].glass
	var p:Vector3=g.global_position+g.global_basis.z*.85
	if r.cam.position.z<1.5 and p.z>1.5:await go(-1.55,1.3)
	elif r.cam.position.z>1.5 and p.z<1.5:await go(-1.55,1.4)
	if r.cam.position.x<-2.4 and r.cam.position.z>2.9:await go(-2.1,3.15)
	await go(clampf(p.x,-2.9,-1.2),clampf(p.z,1.05,3.2),.14)
	await look(Vector3(g.global_position.x,1.5,g.global_position.z))
