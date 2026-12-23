extends SceneTree
## A room is made in small steps while he plays dice. Which steps are not small?   -s tests/steps_look.gd -- F042 SCOPO ...
## Real time, needs a renderer. A line for every step over 14 ms: how long, and between which two lines of the room it happened.
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func where(s: Array) -> String:
	var o := []
	for q in s.slice(1): 
		if not str(q.source).ends_with("steps_look.gd"): o.append("%s:%d" % [str(q.source).get_file().get_basename(), q.line])
	return "<".join(o.slice(0,4))
func run():
	var Room = load("res://scripts/rooms/room.gd")
	Room.leave_mouse = true
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	load("res://scripts/core/first_light.gd").strike(m)
	await create_timer(3.).timeout
	for id in OS.get_cmdline_user_args():
		var path: String = {"F001": "res://scripts/hall.gd", "M008": m.dive_path()}.get(id, m.fears.Registry.room_path(id))
		ResourceLoader.load_threaded_request(path)
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: await process_frame
		var a := Time.get_ticks_usec()
		var res = ResourceLoader.load_threaded_get(path)
		var room = res.instantiate() if res is PackedScene else res.new()
		var made := (Time.get_ticks_usec()-a)/1000.
		m.meta.add_child(room)
		if id == "M008": room.entry = "Shop"
		elif id != "F001": m.fears.ready_room(room, id)
		Room.made_in = []
		a = Time.get_ticks_usec()
		room.start(m, true)
		var start := (Time.get_ticks_usec()-a)/1000.
		var t := Time.get_ticks_msec()
		var last := Time.get_ticks_usec()
		var slow := []
		var known := [0,0,0,0,0]
		while not room.made_ready and Time.get_ticks_msec()-t < 45000:
			await process_frame
			var now := Time.get_ticks_usec()
			if now-last > 25000: slow.append([int((now-last)/1000.), Room.made_in.size()])
			var kinds := [0,1,2,3,4].map(func(k): return RenderingServer.get_rendering_info([RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS,RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH,RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW,RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION][k]))
			if now-last > 150000 or kinds[3] != known[3]: print("  LONG %s %d ms after step %d: canvas %d mesh %d surface %d draw %d special %d" % [id, (now-last)/1000., Room.made_in.size(), kinds[0]-known[0], kinds[1]-known[1], kinds[2]-known[2], kinds[3]-known[3], kinds[4]-known[4]])
			known = kinds
			last = now
		var sum := 0.
		for s in Room.made_in: sum += s[0]
		print("ROOM %s ready %s after %.1f s, new %.0f start %.0f ms, %d steps %.0f ms, pictures over 25 ms: %d" % [id, room.made_ready, (Time.get_ticks_msec()-t)/1000., made, start, Room.made_in.size(), sum, slow.size()])
		for i in Room.made_in.size():
			if Room.made_in[i][0] > 14.: print("  STEP %s %.0f ms  %s  ..  %s" % [id, Room.made_in[i][0], where(Room.made_in[i-1][1]) if i else "start", where(Room.made_in[i][1])])
		slow.sort()
		slow.reverse()
		print("  WORST %s %s" % [id, " ".join(slow.slice(0,10).map(func(q): return "%d@%d" % q))])
		Room.made_in = null
		room.queue_free()
		for k in 8: await process_frame
	print("PASS steps_look")
	quit()
