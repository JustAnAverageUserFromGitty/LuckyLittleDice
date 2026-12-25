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

## The stairs are played in stairs_play.gd. Here only the door at the end, and that everything is as it was afterwards.
func play_F051():
	await frames(145)
	assert(r.soft==mode.ends_with("_gentle"))
	await snap("stairs")
	r.number=1
	r.change=""
	r.stage="count"
	r.at_=.9
	r.was_at=.9
	r.cam.position=Vector3(r.Place.MID,r.eye,r.Place.TOP+.02)
	r.was_xz=Vector2(r.cam.position.x,r.cam.position.z)
	r.yaw=PI*.5+.4
	on(KEY_W,true)
	await upto(func():return r.number==0,6.,"down the last of them")
	on(KEY_W,false)
	await frames(30)
	if not r.soft:
		assert(r.stage=="nought")
		r._lets_go()
	r.cam.position=Vector3(0,r.eye,.1)
	r.yaw=PI
	await frames(12)
	assert(r.offered=="Open the door")
	key(KEY_E)
	assert(r.opening)
	while is_instance_valid(r) and r.exiting<0.:await process_frame
