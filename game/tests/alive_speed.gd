extends SceneTree
## What Pip's face costs at 1080p. Real time, no frame limit, nothing else running. Milliseconds on the graphics card and in scripts.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	Engine.max_fps=0
	var vp:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	await create_timer(22.).timeout
	print("SIZE ",root.size," ",RenderingServer.get_video_adapter_name())
	for c in [["no moving face",null],["drawn",{}],["stage 10",{"wounds":6,"sewn":6}],["tape 032 final",{"final":true}],["A kept smile",{"final":true,"design":0}],["B hollow",{"final":true,"design":1}],["C portrait",{"final":true,"design":2}],["C and an odd moment",{"final":true,"design":2,"after":true,"quick":true}],["no moving face",null]]:
		m.alive.set_process(c[1]!=null)
		if c[1]==null:
			m.alive.form=""
			m.alive.live=0.
			m.pip_rect.material=null
		else:m.alive.preview=c[1]
		await create_timer(1.2).timeout
		var gpu:=[]
		var all:=[]
		for i in 700:
			m.glow=80.
			var a:=Time.get_ticks_usec()
			await process_frame
			all.append((Time.get_ticks_usec()-a)/1000.)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		gpu.sort()
		all.sort()
		print("SPEED %-22s gpu %.2f ms  frame %.2f ms  slowest 1%% %.2f ms"%[c[0],gpu[350],all[350],all[693]])
	quit()
