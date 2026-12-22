extends SceneTree
## The five friend disappearances. -- door|mirror|error|window|board|all [gentle] [rest] [shots] [film]
## Checks: Esc stops everything, leaving halfway puts the table back, a full play ends by itself with the same board, the same five friends
## and the same save, and none of them is scheduled. The window's two buttons are pressed for real.
const IDS:=["bye_door","bye_mirror","bye_error","bye_window","bye_board"]
var m
var args:=OS.get_cmdline_user_args()
var how:=""
var data:={}
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func key(code:Key):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	root.push_input(k,true)
func board()->String:
	var d:={}
	for k in m.events.KEEP:d[k]=m.get(k)
	for i in 5:d["seat%d"%i]=[m.hz.gone(i),m.die_rects[i].get_parent().modulate.a,m.friend_icons[i].visible,m.name_lbls[i].text]
	d.wounds=[m.hz.answers.get("wounds",0),m.hz.answers.get("sewn",0)]
	return JSON.stringify(d)
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=maxf(m.glow,60.)
		await process_frame
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.text_speed=45.
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	await secs(1.)
	m.do_roll()
	while m.busy:await process_frame
	await secs(2.)
	m.events.finished.connect(func(_id,h,d):
		how=h
		data=d)
	for id in IDS:
		if args.has("all") or args.has(id.trim_prefix("bye_")):await one(id)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func one(id:String):
	var was:=board()
	if not args.has("film"):
		check(m.events.info(id).suggest==99,"not scheduled")
		check(m.events.play(id),"starts "+id)
		var e=m.events.now
		while e.t<9.:await process_frame
		key(KEY_ESCAPE)
		var at:float=e.t
		await secs(.5)
		check(e.held and e.t==at,"Esc stops it")
		e.finish("left")
		await secs(.3)
		check(how=="left" and board()==was and m.pip_rect.self_modulate.a==1.,"left clean "+id)
	how=""
	check(m.events.play(id,{"gentle":args.has("gentle")}),"plays "+id)
	var ev=m.events.now
	var n:=0
	var long:=0.
	var asked:=0
	var since:=0
	while is_instance_valid(ev) and not ev.over:
		n+=1
		long=ev.t
		if id=="bye_window" and ev.ask.visible:
			since+=1
			if since==75:
				asked+=1
				var b:Array=ev.ask.find_children("*","Button",true,false)
				var to:Button=b[1 if args.has("rest") or asked==2 else 0]
				for down in [true,false]:
					var e:=InputEventMouseButton.new()
					e.button_index=MOUSE_BUTTON_LEFT
					e.pressed=down
					e.position=to.get_global_rect().get_center()
					e.global_position=e.position
					root.push_input(e,true)
		else:since=0
		if args.has("shots") and n%75==0:
			await RenderingServer.frame_post_draw
			var im:Image=root.get_texture().get_image()
			im.resize(640,360,Image.INTERPOLATE_NEAREST)
			im.save_png("user://%s_%04d.png"%[id,n])
		await process_frame
		check(n<30*150,"ends "+id)
	await secs(.3)
	check(how=="completed","finished "+id+": "+how)
	check(board()==was,"the table is as it was "+id)
	if id=="bye_window":check(asked==(1 if args.has("rest") else 2) and data.waits==(0 if args.has("rest") else 1),"buttons %d %s"%[asked,data])
	if args.has("film"):await secs(3.)
	print("PASS ",id," ",snappedf(long,.1)," s ",args)
