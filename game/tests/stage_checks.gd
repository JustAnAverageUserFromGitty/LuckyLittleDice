extends SceneTree
var m
var sheet:=Image.create_empty(1080,540,false,Image.FORMAT_RGBA8)
var errors:=0
func check(ok,what):
	print(what," ",ok)
	if not ok:errors+=1
func snap(i):
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	sheet.blit_rect(im,Rect2i(0,0,270,270),Vector2i(i%4*270,i/4*270))
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("test")
func test():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	root.size=Vector2i(1920,1080)
	var T=m.touch
	var mo=m.morph
	var A=m.alive
	var desk=m.meta.desk
	var hold=[]
	for row in T.LIST:
		if row[0]=="a_paw":hold=row
	for node in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,mo,T,A]:
		if node is Node:node.set_process(false)
	m.bubble_lbl.visible_characters=-1
	mo.itch_progress=2.
	mo._itch_tick(.56)
	await snap(0)
	T.start(hold,true)
	T.mouse=m.pip_rect.position+Vector2(51,35)
	for i in 18:
		T.undo()
		T._process(.05)
	check(not mo.itch_paw.visible,"one gesture")
	await snap(1)
	T.mouse+=Vector2(10,0)
	T.undo()
	T._process(.016)
	var q=T.paws[0]
	check((q.position+q.pivot_offset).distance_to(T.mouse)<1.,"contact")
	await snap(2)
	T.mouse+=Vector2(180,0)
	for i in 8:
		T.undo()
		T._process(.05)
	check(T.paws.is_empty() or T.paws[0].modulate.a<.05 or not T.paws[0].visible,"lost contact releases")
	T.stop()
	mo._stop_itch()
	T.start(hold,true)
	m.bubble_lbl.visible_characters=1
	for i in 100:
		T.undo()
		T._process(.05)
	check(T.paws.is_empty(),"unrelated dialogue timeout")
	T.stop()
	m.bubble_lbl.visible_characters=-1
	T.start(hold,true)
	mo.busy=true
	T._process(.01)
	check(T.paws.is_empty(),"morph interrupt")
	mo.busy=false
	T.stop()
	T.undo()
	for i in 5:
		if i==2:A.preview={"final":true,"design":0}
		A.touch=["normal","happy","normal","worried","smile"][i]
		A.mouse=Vector2(600,338)
		for j in 30:A._process(.016)
		await snap(3+i)
	sheet.save_png("user://sheet.png")
	A.preview={}
	A.touch=""
	T.start(hold,true)
	m.menus.toggle_pause()
	T._process(.05)
	check(T.paws.is_empty() and m.menus.pause_panel.visible,"pause cleanup")
	m.menus.toggle_pause()
	T.start(hold,true)
	mo.on_new_run()
	check(T.paws.is_empty() and not mo.itch_paw.visible,"restart cleanup")
	check(A.gaze[0].is_equal_approx(A.gaze[1]),"shared fixation")
	desk.pending_visit=true
	var previous_id=desk.visit_id
	desk.put_back()
	check(not desk.pending_visit and desk.visit_id!=previous_id,"cancel pending")
	desk._make()
	var win=desk.win
	win.size=Vector2i(128,128)
	win.position=Vector2i(-5400,-3100)
	desk.tex.size=Vector2(128,128)
	desk.tex.texture=m.pip_tex.normal
	win.show()
	for j in 5:await process_frame
	var buf=win.get_texture().get_image()
	print("native ",win.transparent," bg ",win.transparent_bg," corners ",buf.get_pixel(0,0)," centre ",buf.get_pixel(64,64))
	check(win.transparent and win.mouse_passthrough and win.unfocusable and buf.get_pixel(0,0).a<.01 and buf.get_pixel(64,64).a>.9,"window")
	var wid=win.get_window_id()
	print("compositor ",DisplayServer.is_window_transparency_available()," driver ",RenderingServer.get_current_rendering_driver_name()," native flag ",DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_TRANSPARENT,wid))
	for side in [96,192,128]:
		win.hide()
		await process_frame
		win.size=Vector2i(side,side)
		desk.tex.size=Vector2(side,side)
		win.show()
		for tick in 5:await process_frame
		buf=win.get_texture().get_image()
		check(buf.get_size()==win.size and buf.get_pixel(0,0).a<.01 and buf.get_pixel(side/2,side/2).a>.9,"reshow %d"%side)
	win.hide()
	await preload("res://tests/finish_audio.gd").drain(m)
	print("end errors ",errors)
	quit(errors)
