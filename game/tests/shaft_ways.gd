extends "res://tests/shaft_play.gd"
## Both ways between the dice table and Sounding Line, in motion, and the man on the landing.
## -- [in] [man] [out] [gentle] [shots] [skip] [film]. Without in, man or out: all three. Saves user://ways_*.png with `shots`.
const SEEN:=["score","target","coins","round_n","phase","hands","rolls","cur","held","busy","anim_lock","pending","process_mode"]
var last_shot:=-9.
var grabbed:={}

func state()->Dictionary:
	var out:={}
	for k in SEEN:out[k]=var_to_str(m.get(k))
	for i in m.die_rects.size():out["die%d"%i]=[m.die_rects[i].position,m.die_rects[i].rotation,m.die_rects[i].scale,m.die_rects[i].texture]
	var told_:Dictionary=m.hz.answers.duplicate(true)
	told_.erase("play_s")             # the clock of the whole game: one frame more
	out["answers"]=var_to_str(told_)
	out["bar"]=m.goal_lbl.text
	out["music"]=m.sfx.music.stream_paused
	out["mouse"]=Input.mouse_mode
	return out

func pic(id:String,every:=.0,clock:=0.):
	if not args.has("shots"):return
	if every>0.:
		if clock-last_shot<every:return
		last_shot=clock
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://ways_%s.jpg"%id,.9)

func small(i:Image)->Image:
	i.resize(640,360,Image.INTERPOLATE_LANCZOS)
	i.convert(Image.FORMAT_RGB8)
	return i

func apart(a:Image,b:Image)->float:
	var x:=a.get_data()
	var y:=b.get_data()
	var sum:=0
	for i in x.size():sum+=absi(x[i]-y[i])
	return sum/float(x.size())

func run():
	var gentle:=args.has("gentle")
	var all:=not (args.has("in") or args.has("man") or args.has("out"))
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
	m.score=84
	m.refresh()
	await create_timer(1.5).timeout
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(not m.fears.open_room("F014",false),"the story cannot open it yet")
	var before:=state()
	check(m.fears.open_room("F014",true),"opens")
	r=m.meta.hall
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	var table:Image=small(r.picture.get_image())
	check(r.preview and r._title().size()==2,"named in a preview")
	r.preview=false
	check(r._title().is_empty(),"and not in the story")
	r.preview=true
	await RenderingServer.frame_post_draw
	var off:=apart(table,small(root.get_texture().get_image()))
	check(off<2.,"the first frame is the table: %.2f"%off)
	if args.has("skip"):
		key(KEY_E)
		await process_frame
		await process_frame
		check(r.t>=r.controls_at,"E goes straight in")
	var slow:float=r.way_in.slow
	while r.t<r.controls_at:
		await pic("in_%05.2f"%r.t,.3,r.t)
		if r.t>4.75*slow and r.t<4.85*slow:check(r.counter.text=="060.0" and r.way_in.digits.text=="060.0","one number, twice: %s %s"%[r.counter.text,r.way_in.digits.text])
		if r.t>2. and r.t<2.2 and not told.has("p"):
			told.p=true
			key(KEY_ESCAPE)
			var at:float=r.t
			for i in 10:await process_frame
			check(r.t==at,"pause holds the way in")
			key(KEY_ESCAPE)
		await process_frame
	check(r.paid<.4 and absf(r.stand.x-r.AT_WINCH.x)<.01,"the weight is up and he is at the winch")
	if all or args.has("man"):await man(gentle)
	if all or args.has("out"):await out(table,before,gentle)
	print("PASS ways ",args)
	if args.has("film"):await create_timer(2.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

var told:={}

func man(gentle:bool):
	last_shot=-9.
	await wait(1.)
	await go(Vector3(1.05,0,-2.95))
	await look(BELOW,1.4)
	while r.meet<0:await process_frame
	check(r.tunnel>.2 or r.soft,"the depth comes before the man: %s"%r.tunnel)
	var limit:float=r.t+70.
	var began:float=r.t
	while r.stage==r.LOOK and r.t<limit:
		if r.offered!="" and r.talking():
			await wait(1.1)
			await pic("man_ask%d"%r.meet)
			key(KEY_E)
			await process_frame
		if r.gone<0.:await pic("man_%05.1f"%r.t,2.,r.t)
		else:await pic("man_%05.1f"%r.t,.8,r.t)
		if r.gone<0. and r.meet==4:close_up("man")
		if r.gone>0. and r.t-r.gone>4.:close_up("climb")
		await process_frame
	check(r.stage==r.BOLT,"the conversation ends, at beat %d"%r.meet)
	check(not r.man_root.visible,"and he is gone")
	print("MAN scene %.1f s, from his first word to the dark %.1f s"%[r.t-began,r.gone-began])
	# Letting the weight down takes his head down with it, wherever he was looking.
	r.to_stage(r.SOUND1)
	await go(r.AT_WINCH)
	await look(r.WINCH+Vector3(-.05,.95,-.3))
	await press("Let the line down")
	var e:=InputEventMouseMotion.new()
	for i in 45:
		e.screen_relative=Vector2(0,-6)
		r._input(e)
		await process_frame
	check(r.gaze>.6 and r.cam.rotation.x<-.8,"he looks down: %.2f %.2f"%[r.gaze,r.cam.rotation.x])
	await pic("forced")
	await wait(3.)
	check(gentle or r.loops.maw.get_meta("k")>.3,"and hears it: %s"%r.loops.maw.get_meta("k"))

## One near look at him, as nobody in the game ever gets.
func close_up(id:String):
	if not args.has("shots") or grabbed.has(id):return
	grabbed[id]=true
	var eye:=Camera3D.new()
	r.view.add_child(eye)
	var at:Vector3=r.man.global_position-Vector3(0,.5,0)
	var lit:=OmniLight3D.new()
	eye.add_child(lit)
	lit.light_energy=2.
	var b:Basis=r.man_root.global_basis
	eye.look_at_from_position(at+b*Vector3(1.3,.5,2.4),at)
	eye.fov=45.
	eye.current=true
	r.lens.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	r.view.get_texture().get_image().save_jpg("user://ways_near_%s.jpg"%id,.9)
	r.cam.current=true
	r.lens.show()
	eye.queue_free()

func out(table:Image,before:Dictionary,gentle:bool):
	last_shot=-9.
	for side in 2:r.forced=0.
	r.running=false
	r.to_stage(r.BLAST)
	r.title_in=1e6
	r.tin_at=-1.
	await wait(1.)
	r.to_stage(r.DONE)
	r.way_out.start()
	var seen_pip:=false
	var shot_:Image
	while is_instance_valid(r):
		var u:float=r.way_out.u
		await pic("out_%05.2f"%u,.3 if u<6. or u>18. else (.2 if u<9.4 else .6),u)
		if not is_instance_valid(r):break
		if r.line=="I'm somebody!":seen_pip=true
		# His finger has to be on the key when the number appears.
		if u>r.way_out.DIAL[0] and u<r.way_out.CALL+.3 and r.holds.has(1):
			var hand=r.arms[1].arm
			var tip:Vector3=hand.bones.global_transform*hand.bones.get_bone_global_pose(hand.bones.find_bone("index2"))*Vector3(0,0,-.020)
			var near:Vector3=r.way_out.phone.transform.affine_inverse()*tip
			var want:Vector3=r.way_out.phone.transform.affine_inverse()*r.holds[1].aim
			var palm:Vector3=hand.global_basis.orthonormalized().inverse()*(r.holds[1].aim-tip)
			print("TIP u %.2f tip on phone %.3v wanted %.3v miss in palm %.3v"%[u,near,want,palm])
		if u>r.way_out.END-.12:
			await RenderingServer.frame_post_draw
			shot_=root.get_texture().get_image()
		await process_frame
	check(seen_pip,"Pip answers")
	check(result=="completed","comes back, "+result)
	var after:=state()
	for k in before:check(str(before[k])==str(after[k]),"%s was %s, is %s"%[k,before[k],after[k]])
	var d:=apart(table,small(shot_))
	check(d<2.,"the last frame is the table: %.2f"%d)
	await pic("home")
	check(not m.fears.room_done("F014"),"no credit from a preview")
