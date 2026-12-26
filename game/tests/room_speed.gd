extends SceneTree
## Real frame times of a room at full size, no vertical sync. Run alone. -s tests/room_speed.gd -- ID shots x
const SPOTS:={"SCOPO":[["house",Vector3(-16,1.66,6),Vector3(-13.5,1.4,3.1),"house"],["street",Vector3(-9,1.66,5.5),Vector3(0,1.6,-40),"street"],
	["picnic",Vector3(6.4,1.66,-20),Vector3(9.6,.6,-26),"street"],["gate",Vector3(0,1.66,-70),Vector3(-3,1,-95),"park"],["back",Vector3(2,1.66,-100),Vector3(0,1.4,-40),"alone"],["window",Vector3.ZERO,Vector3.ZERO,"window"]],
	"TRYPANO":[],
	"F032":[["shelf",Vector3(-.2,1.6,-1.6),Vector3(.3,.6,-5.),"puzzle"],["window",Vector3(-.4,1.6,-3.4),Vector3(.3,1.4,-6.2),"puzzle"],["back",Vector3(.2,1.6,-5.2),Vector3(-.4,.6,-1.),"puzzle"],["crowd",Vector3(.2,1.6,-5.2),Vector3(-.2,.4,-3.),"stand"],["far",Vector3(0,1.6,1.1),Vector3(0,.7,6.),"puzzle"],["far_back",Vector3(0,1.6,5.8),Vector3(0,.8,0.),"puzzle"]],
	"MARCO":[["door",Vector3(0,1.6,-1.2),Vector3(0,1.4,-12),""],["aisle",Vector3(-4,1.6,-3),Vector3(-4,1.4,-15),""],["back",Vector3(0,1.6,-18),Vector3(0,1.4,-2),""]],
	"F051":[["top",Vector3(0,1.6,-.4),Vector3(0,-9,-3.),""],["low",Vector3(-1.,.6,-2.2),Vector3(.3,-1.2,-5.),""]],
	"F031":[["passage",Vector3(-7.5,1.6,2.),Vector3(-3.,1.4,2.),""],["bench",Vector3(2.8,1.6,1.),Vector3(3.6,1.,-1.),""],["showroom",Vector3(1.,1.62,-.6),Vector3(3.7,1.1,-4.6),""],["cubicles",Vector3(5.,1.62,-5.9),Vector3(2.6,1.2,-.5),""]],
	"F041":[["orchard",Vector3(0,1.62,6.),Vector3(-3.4,1.2,0),""],["hives",Vector3(0,1.62,-2.6),Vector3(.3,1.0,-10.),"all"],["back",Vector3(0,1.62,-18.),Vector3(0,1.4,10.),"all"],["shed",Vector3(0,1.62,-18.6),Vector3(-.4,1.2,-24.),"all"]],
	"F007":[["room",Vector3(2.,1.62,-.6),Vector3(-2.4,1.,-7.),""],["cages",Vector3(-1.,1.62,-13.9),Vector3(-1.,1.3,-26.),"dark"],["lines",Vector3(4.,1.62,-29.),Vector3(10.,1.4,-29.4),"dark"]],
	"F081":[["hall",Vector3(.15,1.62,.9),Vector3(0,1.4,-9.),""],["fire",Vector3(.2,1.1,-26.2),Vector3(0,1.4,-14.),"all"],["near",Vector3(.2,1.1,-23.6),Vector3(0,1.4,-14.),"all"]],
	"F083":[["front",Vector3(0,1.62,-2.2),Vector3(0,1.2,-14.),""],["back",Vector3(0,1.62,-14.),Vector3(0,1.3,1.),""]],
	"F042":[["garden",Vector3(.1,1.62,7.3),Vector3(0,1.4,0),""],["house",Vector3(0,1.62,-.6),Vector3(0,1.4,-6.),""],["big",Vector3(0,1.62,-8.8),Vector3(0,1.8,-12.4),""],["back",Vector3(0,1.62,-20.),Vector3(0,1.8,-9.),""]],
	"F065":[["bed",Vector3(-2.,1.6,2.6),Vector3(-4.2,1.2,3.6),""],["wall",Vector3(-2.2,1.6,3.),Vector3(-4.4,1.4,1.),""],["wing",Vector3(-1.95,1.6,4.5),Vector3(-6.,.9,5.6),""]],
	"F002":[["bench",Vector3(-1.,1.6,2.),Vector3(1.,1.,-1.),""],["corner",Vector3(-4.,1.6,-4.),Vector3(3.,1.2,4.),""]],
	"F013":[["first",Vector3(0,1.62,-1.2),Vector3(0,.2,-60.),""],["down",Vector3(0,1.62,-39.5),Vector3(0,-20.,-44.),""],["back",Vector3(0,1.62,-120.),Vector3(0,1.,0),""]],
	"F095":[["living",Vector3(-1.5,1.56,1.),Vector3(2.7,1.,-.3),""],["mirrors",Vector3(-.9,1.56,.9),Vector3(-4,1.3,2.4),""],["door",Vector3(0,1.56,1.6),Vector3(0,1.4,4.),""],["dining",Vector3(1.6,1.56,3.6),Vector3(6.5,.9,6.4),""],["bedroom",Vector3(-1.9,1.56,3.),Vector3(-6.,.9,6.),""],["glass",Vector3(-4.4,1.56,5.6),Vector3(-2.,1.,3.4),""],["passage",Vector3(0,1.56,-1.),Vector3(0,1.3,7.),""]],
	"F094":[["seats",Vector3(0,1.62,1.),Vector3(0,1,-8),""],["stage",Vector3(0,1.62,-2.6),Vector3(0,1.2,2),""]]}
var m
var r
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	call_deferred("run")
func run():
	var id:=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	Engine.max_fps=0
	var vp:RID=r.view.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	print("SIZE ",r.view.size)
	await create_timer(1.).timeout
	r.speed_spot({}) if r.has_method("speed_spot") else null
	if not SPOTS.has(id):
		print("FAIL no spots for ",id)            # or it would wait until its time is over
		quit(1)
		return
	var spots:Array=SPOTS[id] if not SPOTS[id].is_empty() else r.SPOTS
	for s in spots:
		if r.has_method("speed_spot"):r.speed_spot({"at":s[1],"to":s[2],"stage":s[3]})
		else:
			if "intro" in r:r.intro.ended=true
			r.t=maxf(r.t,60.)
			r.controls_at=0.
			if id=="F013":preload("res://tests/on_the_bridge.gd").put(r,s[1].z)
			r.cam.look_at_from_position(s[1],s[2])
			r.yaw=r.cam.rotation.y
			r.pitch=r.cam.rotation.x
			if id=="F032":
				r.to(s[3])
				r.place.bulb.to=1.
				if s[3]=="stand":r._they_stand(3)
		await create_timer(.9).timeout
		if OS.get_cmdline_user_args().has("pictures"):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://spot_%s.png"%s[0])
			continue
		var all:=[]
		var gpu:=0.
		var cpu:=0.
		var to:=Time.get_ticks_msec()+3000
		var last:=Time.get_ticks_usec()
		while Time.get_ticks_msec()<to:
			await process_frame
			var now:=Time.get_ticks_usec()
			all.append((now-last)/1000.)
			last=now
			gpu+=RenderingServer.viewport_get_measured_render_time_gpu(vp)
			cpu+=RenderingServer.viewport_get_measured_render_time_cpu(vp)
		all.sort()
		var n:=all.size()
		print("SPEED %-8s fps %4d  median %.1f  worst1%% %.1f ms  gpu %.1f  draw cpu %.1f  calls %d  script %.1f"%[s[0],n/3.,all[n/2],all[int(n*.99)],gpu/n,cpu/n,RenderingServer.viewport_get_render_info(vp,RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.TIME_PROCESS)*1000.])
		# The pictures in mirrors and on screens are drawn as well, and the numbers above don't have them.
		var others:=[]
		for w in root.find_children("*","SubViewport",true,false):
			if w.get_viewport_rid()==vp or w.render_target_update_mode in [SubViewport.UPDATE_DISABLED,SubViewport.UPDATE_ONCE]:continue
			RenderingServer.viewport_set_measure_render_time(w.get_viewport_rid(),true)
			others.append(w)
		for q in 12:await process_frame
		for w in others:print("  PICTURE %s of %s  gpu %.1f  draw cpu %.1f  calls %d"%[w.size,w.get_parent().name,RenderingServer.viewport_get_measured_render_time_gpu(w.get_viewport_rid()),RenderingServer.viewport_get_measured_render_time_cpu(w.get_viewport_rid()),RenderingServer.viewport_get_render_info(w.get_viewport_rid(),RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	if OS.get_cmdline_user_args().has("walk"):await walk_up()
	print("PASS speed")
	quit()

## "walk": from each spot three times towards what he looks at and back. Is there a jerk, where the mirrors get finer?
func walk_up():
	for s in SPOTS[OS.get_cmdline_user_args()[0]]:
		var worst:=[]
		var n:=0
		var last:=Time.get_ticks_usec()
		for k in 360:
			var u:=.5-.5*cos(TAU*k/120.)
			var from:Vector3=s[1]
			var to:=from.lerp(s[2],clampf(1.-.75/from.distance_to(s[2]),0.,.8))
			var p:=from.lerp(Vector3(to.x,from.y,to.z),u)
			r.cam.look_at_from_position(p,s[2])
			r.yaw=r.cam.rotation.y
			r.pitch=r.cam.rotation.x
			await process_frame
			var now:=Time.get_ticks_usec()
			if k>120:worst.append((now-last)/1000.)
			n+=1
			last=now
		worst.sort()
		worst.reverse()
		print("WALK %-8s worst %s"%[s[0],worst.slice(0,5).map(func(x):return snappedf(x,.1))])
