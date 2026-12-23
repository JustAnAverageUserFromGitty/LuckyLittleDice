extends SceneTree
## How long the player waits: the game's start, opening a 3D room, and every frame over 25 ms on the way. Real time, run alone.
##   -s tests/load_cost.gd -- [ROOM ...]      each room is opened, looked at for 6 seconds and left
var m
var last:=0
var slow:=[]
var stage:="start"
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/fright.gd").off=true
	call_deferred("run")
func tick():
	var now:=Time.get_ticks_usec()
	if last>0 and now-last>25000:slow.append([stage,(now-last)/1000.])
	last=now
func mem()->String:return "ram %d MB, video %d MB, nodes %d, orphans %d"%[OS.get_static_memory_usage()/1048576,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576,Performance.get_monitor(Performance.OBJECT_NODE_COUNT),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]
func run():
	var a:=Time.get_ticks_usec()
	print("START engine up after %d ms"%(a/1000))
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	var p=load("res://main.tscn")
	var b:=Time.get_ticks_usec()
	m=p.instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	var c:=Time.get_ticks_usec()
	root.add_child(m)
	var d:=Time.get_ticks_usec()
	await process_frame
	await process_frame
	print("START scripts %d ms, made %d ms, ready %d ms, first frames %d ms"%[(b-a)/1000,(c-b)/1000,(d-c)/1000,(Time.get_ticks_usec()-d)/1000])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	process_frame.connect(tick)
	stage="table"
	await create_timer(3.).timeout
	print("MEM table: ",mem())
	for id in OS.get_cmdline_user_args():
		if id in ["shots","x"]:continue
		stage=id+" opening"
		var t0:=Time.get_ticks_usec()
		m.menus.play_phobia(id)
		var called:=Time.get_ticks_usec()
		var r=null
		while r==null or not is_instance_valid(r) or not r.visible:
			await process_frame
			r=m.meta.hall if is_instance_valid(m.meta.hall) else m.dive_room
			if Time.get_ticks_usec()-t0>25e6:break
		print("START %s: call %d ms, seen after %d ms"%[id,(called-t0)/1000,(Time.get_ticks_usec()-t0)/1000])
		stage=id+" playing"
		await create_timer(6.).timeout
		print("MEM %s: "%id,mem())
		stage=id+" leaving"
		if is_instance_valid(r):
			if r.has_method("leave"):r.leave("lost")
			else:r.queue_free()
		await create_timer(2.5).timeout
		print("MEM after %s: "%id,mem())
	var by:={}
	for s in slow:
		if not by.has(s[0]):by[s[0]]=[]
		by[s[0]].append(roundf(s[1]))
	for k in by:print("HITCH %s: %s"%[k,by[k]])
	print("PASS load cost")
	quit()
