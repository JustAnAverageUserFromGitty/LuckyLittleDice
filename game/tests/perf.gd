extends SceneTree
## Frame times, with the graphics card and the processor apart. Real time, no --fixed-fps, and nothing else running.
##   -- <dice|email|F001|M008|F014|F095|...> <before|0..3> [seconds]
## frame: from one picture to the next, with vertical sync off. gpu: every view drawn in it. cpu: the game's own work (from the start
## of the frame until drawing begins) and preparing every view.
var m
var g=load("res://scripts/core/graphics.gd")
var work_from:=0
var work:=0.
func _init():
	process_frame.connect(func():work_from=Time.get_ticks_usec())
	RenderingServer.frame_pre_draw.connect(func():work=(Time.get_ticks_usec()-work_from)/1000.)
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func ports()->Array:
	var out:=[root]
	out.append_array(root.find_children("*","SubViewport",true,false))
	return out
func measure(what:String,seconds:float):
	for v in ports():RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(),true)
	for i in 8:await process_frame
	var rows:=[[],[],[]]
	var began:=Time.get_ticks_usec()
	var last:=began
	while Time.get_ticks_usec()-began<seconds*1e6:
		await process_frame
		var now:=Time.get_ticks_usec()
		rows[0].append((now-last)/1000.)
		last=now
		var gpu:=0.
		var cpu:=RenderingServer.get_frame_setup_time_cpu()+work
		for v in ports():
			RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(),true)
			if v is SubViewport and v.render_target_update_mode==SubViewport.UPDATE_DISABLED:continue
			gpu+=RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid())
			cpu+=RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())
		rows[1].append(gpu)
		rows[2].append(cpu)
	var line:="PERF %-22s"%what
	for k in 3:
		var x:Array=rows[k]
		x.sort()
		var s:=0.
		for v in x:s+=v
		line+=" | %s %.2f / %.2f"%[["frame","gpu","cpu"][k],s/x.size(),x[int(x.size()*.99)]]
	print(line,"  (mean / 99th ms, %d frames, %d over 16.7 ms)"%[rows[0].size(),rows[0].filter(func(v):return v>16.7).size()])
func run():
	var a:=OS.get_cmdline_user_args()
	load("res://scripts/rooms/room.gd").leave_mouse=true
	g.loaded=true
	if a[1].is_valid_int():g.preset=int(a[1])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	var big:=OS.get_environment("PERF_SIZE").split("x")
	if big.size()==2:DisplayServer.window_set_size(Vector2i(int(big[0]),int(big[1])))
	for i in 4:await process_frame
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	await create_timer(2.).timeout
	var tag:="%s %s"%[a[0],a[1]]
	var secs:=float(a[2]) if a.size()>2 else 6.
	if a[0]=="dice":
		await measure(tag+" table",secs)
		m.do_roll()
		await measure(tag+" rolling",2.)
	elif a[0]=="email":
		m.events.play("email",{"gentle":false})
		await create_timer(1.).timeout
		m.events.now._choose("full")
		for k in 5:
			if is_instance_valid(m.events.now) and not m.events.now.over:await measure(tag+" %d s"%(k*13),13.)
	else:
		m.menus.play_phobia(a[0])
		await create_timer(1.).timeout
		var r=m.meta.hall if is_instance_valid(m.meta.hall) else m.dive_room
		if a[1]=="before":
			r.view.size=Vector2i(3840,2160)          # what every window got before: the size was read from the wrong place
			r.view.scaling_3d_scale=1.
			r.view.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR
			r.view.msaa_3d=Viewport.MSAA_2X
			r.view.positional_shadow_atlas_size=4096
			RenderingServer.environment_set_ssao_quality(2,true,.5,2,50.,300.)
			RenderingServer.environment_set_ssil_quality(2,true,.5,4,50.,300.)
			RenderingServer.environment_set_volumetric_fog_volume_size(64,64)
			RenderingServer.positional_soft_shadow_filter_set_quality(2)
		await create_timer(5.).timeout
		print("VIEW ",r.view.size," drawn at ",r.view.scaling_3d_scale," window ",DisplayServer.window_get_size()," image ",root.get_texture().get_image().get_size()," says ",root.get_texture().get_size())
		if a[0]=="F095":
			r.act_at-=21.
			while r.act!="":await process_frame
			r._throw(1.)
			r.switch("lamp",true)
			r.switch("bath",true)
			for n in r.CROWDS:
				r.glasses[n].away=false
				r.glasses[n].glass.show()
				r.piece(r.CROWDS[n][0]).show()
			r.to_stage(r.HOUSE)
		for k in 3:
			if a[0]=="F095" and is_instance_valid(r):
				# Before the bathroom mirror, among all the bedroom's mirrors, and at the window.
				var spot:Array=[[-1.9,-1.75,0.,-.05],[-2.3,3.05,-.55,-.02],[3.6,.55,-PI/2,-.02]][k]
				r.cam.position=Vector3(spot[0],r.eye,spot[1])
				r.yaw=spot[2]
				r.pitch=spot[3]
				await create_timer(.7).timeout
			if is_instance_valid(r) and not r.closed:
				await measure(tag+" %d"%(k+1),secs)
				if k==0 and a[0]=="F014":
					r.yaw=-PI/2
					r.pitch=-1.1
	print("PASS perf window ",DisplayServer.window_get_size()," ",RenderingServer.get_video_adapter_name())
	quit()
