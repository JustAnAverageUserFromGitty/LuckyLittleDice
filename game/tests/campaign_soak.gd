extends SceneTree
const Graphics=preload("res://scripts/core/graphics.gd")
var m
var profile:=false
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func sample(tag:String,view:Viewport=root):
	RenderingServer.viewport_set_measure_render_time(view.get_viewport_rid(),true)
	var prev:=Time.get_ticks_usec()
	var wall:=[]
	var cpu:=[]
	var gpu:=[]
	for i in (150 if profile else 24):
		await process_frame
		var now:=Time.get_ticks_usec()
		if i>=(30 if profile else 5):
			wall.append((now-prev)*.001)
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view.get_viewport_rid()))
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view.get_viewport_rid()))
		prev=now
	for a in [wall,cpu,gpu]:a.sort()
	if profile:
		print("BENCH ",tag," size ",view.size," scale ",view.scaling_3d_scale," median/p95 ms wall %.2f/%.2f CPU %.2f/%.2f GPU %.2f/%.2f worst %.2f"%[wall[59],wall[113],cpu[59],cpu[113],gpu[59],gpu[113],wall[-1]])
		return
	print("SAMPLE %s ram %.1f vram %.1f nodes %d orphan %d res %d buses %d median %.2f cpu %.2f gpu %.2f worst %.2f"%[tag,OS.get_static_memory_usage()/1048576.,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.,get_node_count(),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),AudioServer.bus_count,wall[9],cpu[9],gpu[9],wall[-1]])

func run():
	var args:=OS.get_cmdline_user_args()
	var count:=int(args[0])
	profile=args.has("profile")
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.menus.toggle_pause()
	root.size=Vector2i(1920,1080)
	Graphics.choose(2,0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	await sample("before")
	var initial_nodes:=get_node_count()
	for i in count:
		var id:String=args[1] if args.size()>1 else ["F001","MARCO","M008","F095","F014"][i%5]
		if profile:id=["F001","MARCO","M008","F095","F014"][i%5]
		elif id=="mix":id="F014" if i%10==0 else "MARCO"
		m.menus.pause_panel.hide()
		if id=="M008":m.open_dive("Shop")
		elif id=="F001":m.meta._start_hall(true,true)
		elif id=="F014":
			m.campaign.configure(true)
			m.campaign.launching=id
			assert(m.fears.open_room(id))
			m.campaign.launching=""
		else:assert(m.fears.open_room(id,true))
		var r=m.dive_room if id=="M008" else m.meta.hall
		while not r.visible:await process_frame
		await process_frame
		if i<5 or i>=count-5:
			print("SIZE ",id," ",r.view.size," ",r.view.scaling_3d_scale)
			await sample(id+str(i),r.view)
			if profile or i==0 or i==count-1:
				Graphics.choose(0,0)
				await sample("720_"+id+str(i),r.view)
				Graphics.choose(2,0)
		if id!="M008":
			r.pause_room(true)
			await process_frame
			r.pause_room(false)
		r.leave(false)
		while is_instance_valid(r):await process_frame
		m.menus.pause_panel.show()
		for j in 6:await process_frame
		assert(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)==0 and AudioServer.bus_count==10)
		assert(get_node_count()==initial_nodes)
		print("EXIT ",i+1," ",id," ",Time.get_ticks_msec())
		if i<5 or (i+1)%5==0:
			await sample("after"+str(i+1))
			Node.print_orphan_nodes()
	await preload("res://tests/finish_audio.gd").drain(m)
	Node.print_orphan_nodes()
	print("RESULT exits ",count)
	quit()
