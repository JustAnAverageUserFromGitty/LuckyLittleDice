extends SceneTree
## Pip takes the cursor: it always comes back, and at once when you click, press a key, pull hard, or a menu opens. -- [shots]
var m
var shots:=false
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)
	m.touch.mouse=at
func snap(id:String):
	if not shots:return
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	var s:=im.get_width()/640.
	im.get_region(Rect2i(Vector2i.ZERO,Vector2i(Vector2(400,225)*s))).save_png("user://grab_%s.png"%id)
func take(way:String):
	m.touch.stop()
	m.touch._leave(9.)
	m.cursor_grab.last_at=-9999.
	var g=m.cursor_grab
	var at:Vector2=m.pip_rect.global_position+Vector2(62,20)
	point(at)
	m.touch.start(["t_"+way,"A","any",[["held",1.],["giggle",2.]],"grab",[]],true)
	m.touch.plan=way
	var n:=0
	while not g.on and n<60:
		n+=1
		await process_frame
	check(g.on,way+": it isn't taken")
	check(m.cursor_hides==1,"the real one is still showing")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	shots=OS.get_cmdline_user_args().has("shots")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cursor_grab.leave_mouse=true
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock]:
		if n is Node:n.set_process(false)
	m.do_roll()
	while m.busy:await process_frame
	var to:float=m.t_time+1.2
	while m.t_time<to:await process_frame
	var g=m.cursor_grab
	for way in ["throw","eat","bend","stain","keep"]:
		await take(way)
		var k:=0
		var limit:float=m.t_time+7.
		var high:=0.
		var flew:=false
		var hand:=Vector2.ZERO
		var was:=Vector2.ZERO
		while g.on and m.t_time<limit:
			if g.loose:
				high=maxf(high,g.at.x)
				if way=="throw" and not flew:
					flew=true
					# It leaves the way the hand was going, and Pip says so.
					var off:float=absf(angle_difference(hand.angle(),g.speed.angle()))
					print("THROW hand %d px/s at %d deg, cursor %d px/s at %d deg"%[hand.length(),rad_to_deg(hand.angle()),g.speed.length(),rad_to_deg(g.speed.angle())])
					check(off<.35 and g.speed.x>300.,"it goes another way than the hand")
					check(m.bubble_lbl.text=="Yeet!","Pip doesn't say it")
					for j in 8:
						await snap("fly_%02d"%j)
						await process_frame
			elif way=="throw" and not m.touch.paws.is_empty():
				var now:Vector2=m.touch.paws[0].position+m.touch.paws[0].pivot_offset
				hand=(now-was)*30.
				was=now
				if k>30:await snap("arm_%02d"%k)
			if k%7==0:await snap("%s_%02d"%[way,k/7])
			k+=1
			await process_frame
		check(not g.on and m.cursor_hides==0,way+": you never get it back")
		print("WAY ",way," ",snappedf(k/30.,.1)," s, bounces ",g.bounces,", mark '",g.mark,"', thrown to x ",int(high))
		if way in ["throw","eat"]:check(g.bounces>=2,"it flies and bounces")
		check(g.mark==({"eat":"bitten","bend":"bent","stain":"stained"}.get(way,g.mark)),"what is left on it")
		m.touch.stop()
	# At once, whenever you want it.
	await take("keep")
	var e:=InputEventKey.new()
	e.keycode=KEY_ESCAPE
	e.pressed=true
	g._input(e)
	check(not g.on and m.cursor_hides==0,"a key")
	await take("keep")
	for i in 12:await process_frame
	point(Vector2(400,250))
	for i in 3:await process_frame
	check(not g.on and m.cursor_hides==0,"pulling hard")
	await take("throw")
	m.menus.pause_panel.visible=true
	for i in 3:await process_frame
	check(not g.on and m.cursor_hides==0,"the menu")
	m.menus.pause_panel.visible=false
	# Leave it on Pip, and it goes too. And the marks wear off.
	m.touch.stop()
	g.last_at=-9999.
	point(m.pip_rect.global_position+Vector2(34,34))
	to=m.t_time+6.
	while not g.on and m.t_time<to:await process_frame
	check(g.on,"it takes what is left lying on it")
	g.give(false)
	g.set_mark("bent")
	g.mark_t=.1
	for i in 6:await process_frame
	check(g.mark=="","it heals")
	print("PASS cursor")
	quit()
