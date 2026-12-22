extends SceneTree
## "You're just like the others..." from the table and back. -- [gentle] [touch] [shots] [film]
## Checks: the table comes back exactly, Esc stops everything, the volume sliders are there and work, leaving works, the gallery of events is not scheduled.
var m
var args:=OS.get_cmdline_user_args()
var how:=""
var data:={}
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func point(at:Vector2,down:=false):
	var e:InputEvent=InputEventMouseButton.new() if down else InputEventMouseMotion.new()
	if down:
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
	e.position=at
	root.push_input(e,true)
func key(code:Key):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	root.push_input(k,true)
func board()->String:
	var d:={}
	for k in m.events.KEEP:d[k]=m.get(k)
	return JSON.stringify(d)
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:await process_frame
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
	await secs(1.)
	m.do_roll()
	while m.busy:await process_frame
	await secs(2.)
	var P:Vector2=m.pip_rect.position+Vector2(34,30)
	if args.has("film"):
		for i in 4:
			point(P+Vector2(i*5-8,i*3),true)
			await secs([2.6,4.,3.4,.2][i])
			while not m.touch.now.is_empty():await process_frame
	var was:=board()
	var vol:float=m.sfx.sfx_vol
	m.events.finished.connect(func(_id,h,d):
		how=h
		data=d)
	if not args.has("film"):
		check(m.events.play("others"),"starts")
		await secs(2.)
		key(KEY_ESCAPE)
		var e=m.events.now
		var at:float=e.t
		await secs(.5)
		check(e.held and e.t==at,"Esc stops it")
		var bars:Array=e.pause_box.find_children("*","HSlider",true,false)
		check(bars.size()==2,"volume")
		bars[0].value=.3
		check(absf(m.sfx.sfx_vol-.3)<.01,"volume works")
		bars[0].value=vol
		e.finish("left")
		await process_frame
		check(how=="left" and board()==was and m.pip_rect.self_modulate.a==1.,"left clean")
		check(m.events.info("others").suggest==99,"not scheduled")
		await secs(1.)
	check(m.events.play("others",{"gentle":args.has("gentle")}),"plays")
	var ev=m.events.now
	var n:=0
	var asked:=false
	var t0:float=ev.t
	while is_instance_valid(ev) and not ev.over:
		n+=1
		if ev.t<12.:point(P.lerp(Vector2(360,190),smoothstep(2.,9.,ev.t))+Vector2(sin(ev.t*1.3)*9.,cos(ev.t*.9)*6.))
		if ev.waiting:
			asked=true
			if args.has("touch"):
				var k:float=ev.get_meta("w",0.)+.033
				ev.set_meta("w",k)
				point(Vector2(400,250).lerp(ev.pip.at+Vector2(22,20),smoothstep(.8,2.2,k)))
				if k>2.4 and not ev.touched:point(ev.pip.at+Vector2(22,20),true)
			else:point(Vector2(360,190).lerp(Vector2(590,320),smoothstep(0.,3.,ev.t-float(ev.get_meta("s",ev.t)))))
			if not ev.has_meta("s"):ev.set_meta("s",ev.t)
		if args.has("shots") and n%60==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://o_%04d.png"%n)
		await process_frame
		check(n<30*150,"ends")
		if is_instance_valid(ev):t0=ev.t
	check(how=="completed" and asked and data.touched==args.has("touch"),"finished: "+how+str(data))
	check(board()==was,"the table is as it was")
	check(not m.scene() or m.phase=="play","back")
	if args.has("film"):await secs(4.)
	print("PASS others ",args," ",snappedf(t0,.1)," s")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
