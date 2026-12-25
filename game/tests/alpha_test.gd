extends SceneTree
var m
var r
var mode:String
var result=""
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	mode=OS.get_cmdline_user_args()[0]
	call_deferred("run")

func frames(n:int):
	for i in n:await process_frame

func key(code:Key):
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	r._input(e)

func snap(id:String):
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png("user://"+id+".png")

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.menus.marco_echo_test=true
	m.cur=[3,2,1,4,0]
	m.held=[false,true,false,false,true]
	m.refresh()
	var before:=snapshot()
	var id:=mode.trim_suffix("_gentle")
	if id!="MARCO":
		assert(not m.fears.open_room(id,false))
		m.fears.taste().set_limit("motion","avoid")
		assert(not m.fears.open_room(id,true))
		m.fears.taste().set_limit("motion","standard")
	if mode.ends_with("_gentle"):
		m.menus.flashes_ok=false
		m.fears.taste().set_limit("motion","gentle")
	assert(m.fears.open_room(id,true))
	r=m.meta.hall
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	await frames(45)
	key(KEY_ESCAPE)
	var at:float=r.t
	key(KEY_ENTER)
	await frames(6)
	assert(r.room_paused and r.t==at)
	key(KEY_ESCAPE)
	if id=="MARCO":await echo()
	else:await call("play_"+id)
	for i in 230:
		if not is_instance_valid(r):break
		await process_frame
	assert(not is_instance_valid(r) and result=="completed" and not m.mic.live)
	assert(snapshot()==before and not m.fears.room_done(id))
	if id!="MARCO":
		var cue:String={"F014":"breath","F051":"stop here","F095":"4,812"}[id]
		assert(m.bubble_lbl.text.contains(cue))
	print("PASS ",mode," pause, objective, exit and board")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func snapshot()->Array:
	return [m.phase,m.round_n,m.coins,m.score,m.hands,m.rolls,m.cur.duplicate(),m.held.duplicate(),m.process_mode]

func echo():
	assert(r.echo_mode)
	key(KEY_E)

	while not r.intro.ended or r.t<r.controls_at:await process_frame
	r.seeker.config.sight=0.
	r.seeker.gap=100.
	for i in 2:
		r.cam.position=Vector3(0,1.38,-1.-5.*i)
		r.yaw=PI
		await frames(3)
		key(KEY_M)
		await create_timer(1.1).timeout
		assert(r.echo_until>r.t)
		assert(r.caption.text.contains("behind"))
		key(KEY_E)
		assert(r.locks==i)
		r.yaw=0
		await frames(25)
		assert(r.caption.text.contains("ahead"))
		if i==0:await snap("echo")
		key(KEY_E)
		assert(r.locks==i+1)
		await create_timer(1.6).timeout
	r.cam.position=Vector3(0,1.38,-1.)
	key(KEY_E)

## The mirror is a whole encounter now and has its own test: mirror_play.gd.
func play_F095():
	printerr("Use tests/mirror_play.gd -- F095")
	quit(1)

func play_F014():
	printerr("Use tests/shaft_play.gd")
	quit(1)

func on(code:int,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)

func upto(f:Callable,limit:float,what:String):
	var to_:float=r.t+limit
	while is_instance_valid(r) and not f.call():
		assert(r.t<to_,what)
		await process_frame

func play_F051():
	await frames(145)
	assert(r.soft==mode.ends_with("_gentle"))
	await snap("stairs")
	for i in 3:
		r.yaw=0
		r.cam.position.x=0
		on(KEY_W,true)
		for n in 700:
			await process_frame
			if i==0 and n in [40,75,110,150]:await snap("lamps%d"%n)
			if r.pending_mark and absf(r.cam.position.z-r.RESET_Z)<.1 and (i>0 or r.run_<0. and n>75):break
		on(KEY_W,false)
		await frames(2)
		assert(r.pending_mark and absf(r.cam.position.z-r.RESET_Z)<.35)                # he walks up to 2.95 m/s since 24 December
		if i==0:
			assert(r.ran)
			for q in r.lamps_:assert(q.to==1.)
		r.yaw=PI
		r.pitch=.15
		await frames(6)
		if i==0:await snap("return")
		if i==2 and not r.soft:
			assert(r.caught>0. and not r.held_at.is_empty())
			await snap("caught")
			await upto(func():return r.caught_done,5.,"he is let go")
			assert(r.held_at.is_empty())
			r.yaw=PI
			await frames(30)
		r.cam.position.x=-r.chalk*.73
		await frames(4)
		key(KEY_E)
		assert(r.marks==i)
		r.cam.position.x=r.chalk*.73
		await frames(4)
		key(KEY_E)
		assert(r.marks==i+1)
		if i<2:
			r.yaw=0
			r.pitch=-.12
			await frames(80)
			await snap("round%d"%(i+1))
			r.yaw=PI
			await frames(4)
	await frames(45)
	key(KEY_E)
	assert(not r.opening)
	await upto(func():return r.horde_state==1,5.,"they are there")
	await frames(20)
	r.yaw=0.
	await upto(func():return r.horde_state==2,5.,"he sees them")
	for q in [["all",1.2],["out",2.6],["dark",4.4],["there",5.25],["over",5.5]]:
		await upto(func():return r.t-r.done_.saw>q[1] or r.horde_state==3,8.,"through it")
		await snap("horde_"+q[0])
	await upto(func():return r.horde_state==3,6.,"they are gone")
	assert(r.horde.is_empty() and r.held_at.is_empty())
	await frames(60)
	r.cam.position.z=r.RESET_Z
	r.yaw=PI
	await frames(4)
	if not r.soft:assert(r.shock.struck==2)
	var meshes:int=r.view.find_children("*","MeshInstance3D",true,false).size()
	var nodes:int=r.view.get_child_count()
	for turn in 100:
		r.cam.position.z=r.RESET_Z-r.RUN
		r.repeat_flight()
	assert(r.view.get_child_count()==nodes and r.marks==3)
	assert(r.view.find_children("*","MeshInstance3D",true,false).size()==meshes)
	print("Hits ",r.shock.struck)
	print("Stair meshes ",meshes," after ",r.loops," flights")
	key(KEY_E)
	assert(r.opening)
	for i in 6:
		await frames(26)
		if is_instance_valid(r):await snap("open%d"%i)
