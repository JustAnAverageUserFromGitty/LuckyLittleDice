extends SceneTree
## Frame times of The Warning Email, all of it, in real time. Run alone, without --fixed-fps.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	await create_timer(1.5).timeout
	m.events.play("email",{"gentle":false})
	var e=m.events.now
	await create_timer(1.).timeout
	e._choose("full")
	var from:float=e.t
	var parts:={}
	var last:=Time.get_ticks_usec()
	while is_instance_valid(e) and not e.over:
		await process_frame
		var now:=Time.get_ticks_usec()
		if not is_instance_valid(e):break
		var k:=int((e.t-from)/20.)*20
		if not parts.has(k):parts[k]=[]
		parts[k].append((now-last)/1000.)
		last=now
	for k in parts:
		var x:Array=parts[k]
		x.sort()
		var sum:=0.
		for v in x:sum+=v
		print("COST email from %d s: mean %.2f ms, 99th %.2f, worst %.2f over %d frames"%[k,sum/x.size(),x[int(x.size()*.99)],x[-1],x.size()])
	print("PASS email cost, window ",DisplayServer.window_get_size())
	quit()
