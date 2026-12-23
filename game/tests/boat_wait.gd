extends SceneTree
## How long the boat (Out of Reach) keeps the player waiting, in real time and with every standstill: from the shop to its first
## picture, then its first seconds, the splash, and the moment the ending is made. Run windowed, not headless, without --fixed-fps,
## with APPDATA inside .wipe-check/m032/. Prints WAIT lines; pictures over 50 ms are listed.
var table
var room
var last:=0
var over:=[]
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("begin")
func tick():
	await process_frame
	var now:=Time.get_ticks_usec()
	var ms:=(now-last)/1000.
	last=now
	if ms>50.:
		over.append(roundi(ms))
		if ms>150. and OS.get_environment("WHERE")!="":
			var r=table.dive_room
			var how:="no room"
			if is_instance_valid(r):
				how="programs %d, sea %s, wreck %d, optics %s, take %s"%[Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),r.world.sea.get_child_count(),r.world.wreck.get_child_count(),r.snapshot.get_parent()!=null,"no" if r.take==null else str(r.take.stage.get_child_count())]
			print("  %d ms: %s"%[ms,how])
func told(what:String,from:int):
	print("WAIT %s: %d ms, standstills over 50 ms: %s"%[what,Time.get_ticks_msec()-from,over])
	over=[]
func begin():
	table=load("res://main.tscn").instantiate()
	table.save_path="user://test_save.json"
	table.skip_menu=true
	root.add_child(table)
	table.menus.outside_ok=false
	table.mic.allowed=false
	table.menus.camera_filter=2
	table.tut=-1
	table.phase="shop"
	table._gen_shop()
	table.refresh()
	for i in 90:await process_frame
	last=Time.get_ticks_usec()
	table.dive_armed=true
	var from:=Time.get_ticks_msec()
	if "ahead" in OS.get_cmdline_user_args():     # as the story does it: made while he plays, then gone into
		var made=load(table.dive_path()).new()
		table.add_child(made)
		made.entry="Shop"
		made.start(table,true)
		table.dive_armed=false
		while not made.made_ready:await tick()
		told("made while he plays",from)
		for i in 60:await tick()
		over=[]
		from=Time.get_ticks_msec()
		table.open_dive("Shop",false,made)
	else:table._dive_shop(2.6)
	for i in 6000:
		await tick()
		room=table.dive_room
		if is_instance_valid(room) and room.visible and room.room_started:break
	told("shop to boat",from)
	from=Time.get_ticks_msec()
	while Time.get_ticks_msec()-from<4000:await tick()
	told("first 4 s of the boat",from)
	for at in [[55.,"mirror",2000],[88.,"deck",2000],[123.2,"jump and splash",8000]]:
		room.set_process(false)
		while room.sequence.time<at[0]:
			room.sequence.advance(.2)
		room.set_process(true)
		await tick()
		over=[]
		from=Time.get_ticks_msec()
		while Time.get_ticks_msec()-from<at[2]:await tick()
		told(at[1],from)
	room.sequence.finish("complete")
	for i in 120:await tick()
	over=[]
	from=Time.get_ticks_msec()
	room.collected=true
	for i in 200:await tick()
	told("he takes the mitten",from)
	from=Time.get_ticks_msec()
	room._change("Ending")
	for i in 90:await tick()
	told("into the ending",from)
	print("PASS boat wait" if is_instance_valid(room.morning) else "FAIL no ending")
	room.leave(false)
	for i in 400:
		if not is_instance_valid(room):break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0)
