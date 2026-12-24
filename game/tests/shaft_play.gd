extends SceneTree
## Plays Sounding Line from the door to the cut. -- [gentle] [film] [shots] [grips] [odd] [hold|none] [late]
## hold: takes the rope and never pulls. none: leaves it alone. late: starts at the third sounding.
## odd: brakes early, pauses mid-drop and overshoots. film: slower, human pacing.
var m
var r
var args:=OS.get_cmdline_user_args()
var result:=""
var n_shot:=0
var seen:=[]
const BELOW:=Vector3(2.9,-9,-3.0)

func key(code:Key):
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	r._input(e)

## A test never takes the real mouse, the keyboard or the front of the screen.
func quiet():
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_WINDOWED:DisplayServer.window_set_position(Vector2i(-6000,-6000))

var breathed:=0
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)

func wait(s:float):
	var to:float=r.t+s
	while is_instance_valid(r) and r.t<to:await process_frame

func look(p:Vector3,s:=.9):
	var a:=Vector2(r.yaw,r.pitch)
	var from:float=r.t
	while r.t<from+s and r.job.is_empty():
		var d:Vector3=p-r.cam.position
		var k:=smoothstep(0.,1.,(r.t-from)/s)
		r.yaw=lerp_angle(a.x,atan2(-d.x,-d.z),k)
		r.pitch=clampf(lerpf(a.y,head(atan2(d.y,Vector2(d.x,d.z).length())),k),-1.1,1.1)
		await process_frame

## The head tips further than the eyes when he looks right down (f014.gd `lean`): which pitch ends up at this angle?
func head(want:float)->float:
	if want>-.72:return want
	var a:=-1.1
	var b:=-.72
	for i in 20:
		var c:=(a+b)*.5
		if c-.47*smoothstep(.72,1.1,-c)<want:a=c
		else:b=c
	return (a+b)*.5

func go(p:Vector3):
	while r.job.is_empty():
		var d:=Vector2(p.x-r.stand.x,p.z-r.stand.z)
		if d.length()<.06:break
		d=d.normalized()*minf(d.length(),1.45*maxf(.001,root.get_process_delta_time()))
		r.stand+=Vector3(d.x,0,d.y)
		r.travel+=d.length()
		await process_frame

func press(words:String,limit:=6.):
	var to:float=r.t+limit
	while r.offered!=words and r.t<to:await process_frame
	check(r.offered==words,"prompt '%s', got '%s' in stage %d"%[words,r.offered,r.stage])
	key(KEY_E)

func use(words:String,limit:=6.):
	await press(words,limit)
	await idle()

func idle():
	while is_instance_valid(r) and not (r.job.is_empty() and r.rope_work.is_empty()):await process_frame

## The way in (score_line.gd) has its own test, shaft_ways.gd.
func arrive(more:float):
	while r.t<r.controls_at:await process_frame
	await wait(more)

func shot(id:String):
	if not args.has("shots"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shaft_%02d_%s.png"%[n_shot,id])
	n_shot+=1

## Two close looks at whatever his hands are on, from the side and from above, without moving him.
func grip(id:String):
	if not args.has("grips"):return
	var g:Dictionary=r.grasp()
	for side in g:
		var eye:=Camera3D.new()
		r.view.add_child(eye)
		eye.fov=24.
		eye.near=.02
		r.lens.hide()
		for k in 2:
			var at:Vector3=g[side].aim
			var off:=Vector3(-.55,.16,-.28) if k==0 else Vector3(.10,.62,.12)
			if at.x<1.:off=Vector3(.42,.22,.34) if k==0 else Vector3(-.30,.50,.30)
			eye.look_at_from_position(at+off,at,Vector3.UP if k==0 else Vector3.BACK)
			eye.current=true
			await process_frame
			await RenderingServer.frame_post_draw
			r.view.get_texture().get_image().save_png("user://grip_%s_%d_%d.png"%[id,side,k]) if r.view is SubViewport else root.get_texture().get_image().save_png("user://grip_%s_%d_%d.png"%[id,side,k])
		r.cam.current=true
		eye.queue_free()
		r.lens.show()

## Pull the Line: every answer loses the rope, at the same pace, and leads to the same place.
func last(film:bool):
	await sound(9999.,3)
	var how:="held" if args.has("hold") else ("none" if args.has("none") else "pulled")
	await shot("taut")
	if how=="none":
		await wait(1.2)
		await shot("shout")
		await look(Vector3(1.8,1.6,-2.6),.8)
	else:
		await wait(1.35 if film else .5)
		await press("Grab the rope")
		await wait(.45)
		await shot("reach")
		await wait(.7)
		await shot("hold")
		await grip("rope")
		if how=="pulled":
			for k in 3:
				if r.stage!=r.TAUT:break
				await press("Pull")
				await wait(.42)
				await shot("heave%d"%k)
				if k==1:await grip("heave")
				await wait(.9)
	await stage_is(r.LOST)
	if args.has("toolate"):
		await look(Vector3(2.35,.9,-2.5),.2)
		await press("Grab the rope",.6)
		how="late"
	check(not r.offered.contains("Pull"),"no prompt once it's gone")
	await wait(.12)
	await shot("slip")
	var was:int=r.heard
	check(was>5,"things were heard down there: %d"%was)
	while r.gone_at<0.:await process_frame
	check(r.under_us.is_empty(),"and stop dead with the rope")
	if how!="none":
		await wait(.1)
		check(r.burnt>.95,"burnt: %s"%r.burnt)
		await shot("hands")
		await grip("burn")
		await wait(.9)
		await shot("burns")
	while not r.hushed():await process_frame
	check(r.heard==was or r.under_us.is_empty(),"silence")
	while r.t-r.since<4.6:await process_frame
	await look(BELOW,.8)
	check(r.response==how,"response %s"%r.response)
	await shot("dark")
	await stage_is(r.BLAST)
	check(r.dark_below>-40.,"the lamps have gone, %s"%r.dark_below)
	await wait(.25)
	await shot("blast")
	await wait(1.1)
	await shot("after")
	await wait(2.)
	await shot("screams")
	while is_instance_valid(r) and r.stage!=r.DONE:await process_frame

func stage_is(s:int,limit:=14.):
	var to:float=r.t+limit
	while is_instance_valid(r) and r.stage!=s and r.t<to:
		if r.stage==r.LOOK and r.talking():
			to=r.t+limit+4.
			if r.offered!="":
				await wait(.8)
				key(KEY_E)
		await process_frame
	check(r.stage==s,"stage %d, still %d"%[s,r.stage])

func board()->Array:return [m.phase,m.round_n,m.coins,m.score,m.hands,m.rolls,m.cur.duplicate(),m.held.duplicate(),m.process_mode]

func sound(depth:float,which:int):
	await go(r.AT_WINCH)
	await look(r.WINCH+Vector3(-.05,.95,-.3))
	await press("Let the line down")
	await wait(.7)
	if which==1:
		await wait(.7)
		await shot("brake")
		await grip("brake")
	await look(BELOW,1.4)
	if args.has("odd") and which==1:
		await wait(1.5)
		key(KEY_E)
		await wait(.5)
		check(not r.running and r.paid>2. and r.stage==r.SOUND1,"brake holds")
		key(KEY_ESCAPE)
		var at:float=r.paid
		for i in 8:await process_frame
		check(at==r.paid,"pause holds the line")
		key(KEY_ESCAPE)
		await press("Let it down")
	while r.paid<minf(40.,depth*.5):await process_frame
	await shot("line%d"%which)
	if which==3:
		while r.paid<250.:await process_frame
		await shot("line3_deep")
		while r.stage!=r.TAUT:await process_frame
		check(absf(r.paid-r.STOP)<3.,"stops at %s"%r.paid)
		return
	while not r.landed:await process_frame
	await wait(1.1 if not args.has("odd") else 3.2)
	if r.running:key(KEY_E)
	await wait(.3)
	await shot("landed%d"%which)
	await look(r.WINCH+Vector3(0,1.1,-.3))
	check(r.slack()>.45,"slack to take up")
	await press("Take up the slack" if which==1 else "Haul in the slack")
	await wait(1.3 if which==1 else 1.55)
	await shot("crank%d"%which)
	await grip("crank" if which==1 else "haul")
	if which==1:
		await wait(.3)
		await shot("crank1b")
	await idle()
	check(r.counter.text.begins_with("%03d"%int(depth)),"counter tells the truth: "+r.counter.text)

func write(which:int):
	await go(Vector3(.6,0,-3.3))
	await look(r.PAGE)
	await press("Write it down")
	await wait(2.6)
	await shot("write%d"%which)
	await wait(1.1)
	await shot("write%db"%which)
	if which==1:await grip("pencil")
	await idle()

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	quiet()
	call_deferred("run")

func run():
	var gentle:=args.has("gentle")
	var film:=args.has("film")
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
	if film:await create_timer(1.5).timeout
	var before:=board()
	check(not m.fears.open_room("F014",false),"stays out of the campaign")
	m.fears.taste().set_limit("motion","avoid")
	check(not m.fears.open_room("F014",true),"avoid is respected")
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("F014",true),"opens")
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
	seen=r.log_lines
	if args.has("view"):
		# Only the look down: in, a long look, away, and what answers.
		await arrive(2.2)
		r.saw_at=-9999.
		await look(Vector3(1.2,1.2,-3.2),1.2)
		await go(Vector3(1.05,0,-2.95))
		await look(BELOW,2.)
		await wait(13.)
		await look(Vector3(0,1.5,-8),1.1)
		await wait(8.)
		print("PASS view ",args," drop pulled out by ",snappedf(r.drawn,.01)," answers ",r.answered)
		quit()
		return
	if args.has("write"):
		# Only the hand with the pencil: takes it, writes a line, lays it back.   write gauge frames
		await arrive(2.)
		r._enter(3,61)
		r.to_stage(r.WRITE1)
		await go(Vector3(.52,0,-3.80))
		await look(r.PAGE,.5)
		var lay:Transform3D=r.pencil.global_transform
		r.do_write()
		var far:=0.
		var last:Vector3=r.pencil.global_position
		while not r.job.is_empty():
			await process_frame
			far=maxf(far,r.pencil.global_position.distance_to(last))
			last=r.pencil.global_position
		check(r.written>=r.page.length and r.pencil.global_transform.is_equal_approx(lay),"written, and the pencil lies where it lay")
		check(far<.06,"it never jumps (%.3f m in one picture)"%far)
		print("PASS write, fastest ",snappedf(far*1000.,.1)," mm in one picture")
		quit()
		return
	if args.has("breath"):
		# What breathes under everything: it is there, it stops when he looks for it, and it comes back when he has given up.
		await arrive(2.)
		r.stage=r.SOUND3
		r.huge_at=0.
		await look(Vector3(0,1.5,-8),.5)
		var to:float=r.t+8.
		while not is_instance_valid(r.huge) and r.t<to:await process_frame
		check(is_instance_valid(r.huge) and r.huge.playing and r.huge.position.y<-7.,"it breathes, far down")
		await wait(1.5)
		await go(Vector3(1.05,0,-2.95))
		check(is_instance_valid(r.huge),"for as long as he looks elsewhere")
		await look(BELOW,1.)
		await wait(1.)
		check(not is_instance_valid(r.huge),"it holds its breath, gaze %s"%r.gaze)
		await wait(9.)
		check(not is_instance_valid(r.huge),"while he looks")
		await look(Vector3(0,1.5,-8),.5)
		to=r.t+16.
		while not is_instance_valid(r.huge) and r.t<to:await process_frame
		check(is_instance_valid(r.huge),"and goes on when he has given up")
		print("PASS breath ",r.breaths_)
		quit()
		return
	if args.has("late"):
		await arrive(2.)
		r.to_stage(r.SOUND3)
		await last(film)
		for i in 45*maxi(60,Engine.get_frames_per_second() as int):   # by time: the way out is longer than 20 s
			if not is_instance_valid(r):break
			await process_frame
		check(result=="completed","comes back")
		print("PASS shaft ",args)
		if film:await create_timer(1.5).timeout
		await preload("res://tests/finish_audio.gd").drain(m)
		quit()
		return
	await arrive(2.6)
	r.saw_at=-9999.          # the long look belongs to the hole. The man comes after
	await shot("arrive")
	if film:await wait(2.5)
	check(r.soft==gentle,"gentle")
	await look(Vector3(1.2,1.2,-3.2),1.2)
	await go(Vector3(1.05,0,-2.95))
	await look(BELOW,1.6)
	await wait(5. if film else 3.2)
	await shot("look_down")
	await grip("rail")
	check((r.pull==0.) if gentle else (r.pull>.6),"depth illusion %s"%r.pull)
	if not gentle and not film:
		var held:float=r.pitch
		var e:=InputEventMouseMotion.new()
		e.screen_relative=Vector2(0,-40)
		r._input(e)
		check(absf(r.pitch-held-.104)<.001,"the view obeys at once")
		var was:float=r.tunnel
		await look(BELOW,.3)
		await wait(13.)
		check(r.tunnel>was+.5 and r.drawn>.5,"the drop keeps growing: %s, %s"%[r.tunnel,r.drawn])
		await shot("closing")
		await wait(12.)
		await shot("closing_more")
		await look(Vector3(0,1.5,-8),.8)
		await wait(2.6)
		check(r.pull<.05 and r.tunnel<.05,"looking away returns it")
		check(r.answered>0,"the shaft answers")
		await wait(6.)
		check(r.answered>2,"more than once")
		key(KEY_R)
		await look(BELOW)
		await wait(1.2)
		check(r.pull==0.,"R steadies")
		key(KEY_R)
	r.saw_at=0.
	await look(BELOW)
	await stage_is(r.BOLT)
	await look(r.TIN)
	await press("Drop a bolt")
	await wait(1.1)
	await shot("bolt_tin")
	await grip("tin")
	await wait(.9)
	await shot("bolt_out")
	await grip("bolt")
	await idle()
	await stage_is(r.SOUND1)
	await sound(61.,1)
	await stage_is(r.WRITE1)
	await write(1)
	await go(r.AT_WINCH)
	await look(r.WINCH+Vector3(-.2,.8,-.3))
	await use("Bring it up")
	if film:await look(BELOW,1.2)
	await stage_is(r.BOLT2,30.)
	await go(Vector3(1.05,0,-2.95))
	await look(r.TIN)
	await use("Drop a bolt")
	await stage_is(r.SOUND2)
	await sound(214.,2)
	await stage_is(r.WRITE2)
	await write(2)
	await look(r.WINCH+Vector3(0,1.,0))
	await wait(1.)
	check(r.pull_back>0.,"the line is taken")
	await shot("taken")
	await wait(4.)
	await go(r.AT_WINCH)
	await look(r.WINCH+Vector3(-.2,.8,-.3))
	await use("Bring it up",12.)
	await stage_is(r.SOUND3,40.)
	breathed=r.breaths_
	await last(film)
	print("breaths under him: ",breathed)
	check(breathed>1,"something breathes down there")
	var lines:Array=seen
	for i in 45*maxi(60,Engine.get_frames_per_second() as int):   # by time: the way out is longer than 20 s
		if not is_instance_valid(r):break
		await process_frame
	check(not is_instance_valid(r) and result=="completed","comes back, "+result)
	check(board()==before and not m.fears.room_done("F014"),"board unchanged, no reward")
	check(m.bubble_lbl.text.contains("breath"),"return line, got: "+m.bubble_lbl.text)
	print("PASS shaft ",args," stages ",lines)
	if film:await create_timer(3.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
