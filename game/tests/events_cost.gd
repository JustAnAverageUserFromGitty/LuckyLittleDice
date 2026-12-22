extends SceneTree
## Frame times in real time: the plain table, the live eyes, then each sequence at its heaviest.
var m
func measure(what:String,frames:=240):
	var times:=[]
	for i in 20:await process_frame
	var last:=Time.get_ticks_usec()
	for i in frames:
		await process_frame
		var now:=Time.get_ticks_usec()
		times.append((now-last)/1000.)
		last=now
	times.sort()
	var sum:=0.
	for x in times:sum+=x
	print("COST %-22s average %.2f ms, 99%% under %.2f, worst %.2f"%[what,sum/frames,times[int(frames*.99)],times[-1]])
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	await create_timer(1.5).timeout
	print("COST window ",root.size)
	await measure("table")
	m.events.live.start({"arrive":.5,"stay":60.})
	while m.events.live.waiting:await process_frame
	await create_timer(1.).timeout
	await measure("live eyes")
	m.events.live.stop()
	for pair in [["closer",23.5],["closer",33.],["happier",20.],["count",30.],["turns",20.],["turns",50.]]:
		m.events.play(pair[0])
		var ev=m.events.now
		while ev.t<pair[1]:
			Engine.time_scale=12.
			await process_frame
		Engine.time_scale=1.
		await measure("%s at %d s"%pair)
		m.events.cancel()
		for i in 5:await process_frame
	print("PASS cost")
	quit()
