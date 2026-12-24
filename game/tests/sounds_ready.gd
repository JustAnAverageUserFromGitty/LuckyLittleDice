extends SceneTree
## Is every sound a room may ask for already in memory once the room is made?  -s tests/sounds_ready.gd -- F013 [F031 ...]   (a renderer)
## Also writes how long reading each of them would have held the picture.
func _init():call_deferred("run")
func run():
	load("res://scripts/rooms/room.gd").leave_mouse=true
	var Prep=load("res://scripts/core/room_prep.gd")
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	await create_timer(1.).timeout
	var bad:=0
	for id in OS.get_cmdline_user_args():
		var room=load(m.fears.Registry.room_path(id)).new()
		var file:String=room.get_script().resource_path.get_file()
		var wanted:=[]
		for d in Array(Prep.SOUNDS.get(file,"").split(" ",false))+Prep.SOUNDS_ALL:
			for f in ResourceLoader.list_directory("res://audio/"+d):if f.ends_with(".wav"):wanted.append("res://audio/%s/%s"%[d,f])
		var worst:=0.
		var sum:=0.
		for f in wanted:
			if ResourceLoader.has_cached(f):continue
			var t:=Time.get_ticks_usec()
			load(f)
			var ms:=(Time.get_ticks_usec()-t)/1000.
			worst=maxf(worst,ms)
			sum+=ms
		m.meta.add_child(room)
		m.fears.ready_room(room,id)
		room.make_fast=true
		var began:=Time.get_ticks_msec()
		room.start(m,true)
		while not room.made_ready and Time.get_ticks_msec()-began<40000:await process_frame
		var lost:=wanted.filter(func(f):return not ResourceLoader.has_cached(f))
		if lost.size()>0 or wanted.is_empty() or not room.made_ready:bad+=1
		print("%s %s: %d sounds, %d missing %s, held %d, made in %.1f s. One by one: worst %.1f ms, together %.0f ms"%["PASS" if lost.is_empty() and not wanted.is_empty() else "FAIL",id,wanted.size(),lost.size(),lost.slice(0,3),room.sounds_held.size(),(Time.get_ticks_msec()-began)/1000.,worst,sum])
		room.queue_free()
		await create_timer(.3).timeout
	print("PASS sounds_ready" if bad==0 else "FAIL sounds_ready")
	quit(bad)
