extends SceneTree
## The PowerShell drawing (pip_shell.gd): -s tests/shell_test.gd, and with "-- shots x" pictures of all five: user://shell_*.png
var m
func _init() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var shots:="shots" in OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.hz.answers["last_seat"]=3
	m.menus.outside_ok=false
	var want:={"restore":["biscuit.bak' because it does not exist","ItemNotFoundException"],"glow":["DISPLAY:","light on"],"eye":["june_06.png","LastAccessTime"],"leave":["Wait-Process -Id %d"%OS.get_process_id()],"inventory":["1/9/2020 11:58 PM","Logging off session ID 1","PS C:\\Users\\june>"]}
	for kind in want:
		m.meta.show_shell(kind)
		var s=m.meta.shell
		s.set_process(false)
		assert(s.popup==null and not m.meta.archive_visible())
		assert(s.home.position.x>=0 and s.home.end.x<=640 and s.home.position.y>=0 and s.home.end.y<=360)
		var all:=""
		var before:=""
		var t:=0.
		var n:=0
		while not s.closed:
			s._process(1./30.)
			t+=1./30.
			assert(t<32.)
			if not s.closed:
				all=s.current
				if shots and int(t*30.)%75==74:
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("user://shell_%s_%d.png"%[kind,n])
					n+=1
			if s.steps.size()==1:before=s.current
		for q in want[kind]:assert(all.contains(q) or before.contains(q),kind+": "+q)
		assert(not all.to_lower().contains("pip_helper"))
		if kind=="leave":assert(t<6.5)
		print(kind," ",snappedf(t,.1)," s")
		await process_frame
	# it is a window: drag, make big, close, Esc
	for how in 3:
		m.meta.show_shell()
		var s=m.meta.shell
		await process_frame
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		if how==0:
			var esc:=InputEventKey.new()
			esc.keycode=KEY_ESCAPE
			esc.pressed=true
			s._input(esc)
		elif how==1:
			s._grow()
			assert(s.frame.size.is_equal_approx(s.room.size))
			s._grow()
			s.hot=2
			s._mouse(e)
		else:
			var at:Vector2=s.frame.position
			e.position=Vector2(200,5)
			s._mouse(e)
			var move:=InputEventMouseMotion.new()
			move.relative=Vector2(12,9)
			s._mouse(move)
			assert(s.frame.position==at+Vector2(12,9))
			s.dismiss()
		assert(s.closed)
		await process_frame
	if "native" in OS.get_cmdline_user_args():     # opens a real window ON THE SCREEN for a few seconds (Windows moves it back from outside). Only by hand
		var s=preload("res://scripts/pip_shell.gd").new()
		m.add_child(s)
		s.present(true,s.scene_for("inventory",{"user":"player","host":"DESKTOP","guest":"bo","pid":1,"start":0}))
		for k in 200:await process_frame
		await RenderingServer.frame_post_draw
		var im:Image=s.popup.get_texture().get_image()
		im.save_png("user://shell_native.png")
		print("NATIVE ",im.get_size()," at ",s.popup.position," focus ",s.popup.has_focus()," corner ",im.get_pixel(int(s.EDGE*s.u)+1,int(s.EDGE*s.u)+1).a)
		assert(s.popup.visible and not s.popup.has_focus() and im.get_pixel(0,0).a<.1)
		s._grow()
		await process_frame
		s._grow()
		s.popup.close_requested.emit()
		assert(s.closed)
	m.menus.streamer=true
	m.meta.streamer=true
	assert(m.meta.real_name()=="")
	m.meta.open_chat()
	assert(m.meta.archive.tab==1)
	m.meta._close_console()
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS shell")
	quit()
