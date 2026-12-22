extends "res://tests/campaign_soak.gd"
## Which moments of a room still build graphics pipelines after loading. A warm driver cache hides the time they
## take but not that they happen, so this gives the same answer on any launch.
##   --fixed-fps 30 -s tests/pipeline_watch.gd -- MARCO [seconds] [why]
## DRAW is the one that stops the game. Specializations are built in the background. why: what appeared in that frame.
func counts()->Array:
	return [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW,
		RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION].map(func(k):return RenderingServer.get_rendering_info(k))

func sight(r)->Dictionary:
	var out:={}
	if not is_instance_valid(r):return out
	for n in r.find_children("*","VisualInstance3D",true,false):
		if n.is_visible_in_tree() and (not n is Light3D or n.light_energy>.0001):
			out[n]="%s %s %s"%[n.get_class(),r.get_path_to(n),n.mesh.get_class() if n is MeshInstance3D and n.mesh else ""]
			if n is CPUParticles3D and not n.emitting:out.erase(n)
	return out

func run():
	var args:=OS.get_cmdline_user_args()
	var id:String=args[0]
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	root.size=Vector2i(1920,1080)
	Graphics.choose(2,0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if id=="M008":m.open_dive("Shop")
	elif id=="F001":m.meta._start_hall(true,true)
	else:assert(m.fears.open_room(id,true))
	var r=m.dive_room if id=="M008" else m.meta.hall
	while not r.visible:await process_frame
	var was:=counts()
	var late:=0
	var why:=args.has("why")
	var before:=sight(r) if why else {}
	var frames:=int((float(args[1]) if args.size()>1 else 20.)*30.)
	print("LOADED ",id," ",was)
	for i in frames:
		if not is_instance_valid(r):break
		if r.get("unfocused"):r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		await process_frame
		var now:=counts()
		var seen:=sight(r) if why else {}
		if now!=was:
			for n in seen:
				if not before.has(n):print("   new ",seen[n])
			late+=1
			print("LATE ",id," clock %.2f surface +%d draw +%d special +%d"%[r.t if is_instance_valid(r) else -1.,now[0]-was[0],now[1]-was[1],now[2]-was[2]])
			was=now
		before=seen
	print("WATCHED ",id," late moments ",late)
	quit()
