extends "res://tests/alpha_test.gd"
## Frame times in the mirror room, facing the glass (two views of the room) and facing away (one). Run alone, without --fixed-fps.
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	assert(m.fears.open_room("F095",true))
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<4.:await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for shown in [true,false]:
		r.lit=1.
		r.yaw=0. if shown else PI
		var times:=[]
		r.cam.position=Vector3(0,r.eye,-1.6)
		for i in 60:await process_frame
		var last:=Time.get_ticks_usec()
		for i in 900:
			r.cam.position.x=.5*sin(i*.02)
			await process_frame
			var now:=Time.get_ticks_usec()
			times.append((now-last)/1000.)
			last=now
		times.sort()
		var sum:=0.
		for x in times:sum+=x
		print("COST glass ","in view" if shown else "behind "," mean %.2f ms, 99th %.2f, worst %.2f"%[sum/times.size(),times[int(times.size()*.99)],times[-1]])
	print("PASS cost  window ",DisplayServer.window_get_size()," view ",r.view.size)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
