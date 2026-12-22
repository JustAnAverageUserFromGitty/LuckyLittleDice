extends SceneTree
## Run the real shop and launcher with a disposable profile, for recording or input checks.
const DIR="res://../.wipe-check/m032/"
var room
var table
var mode:String
var snapshot:Array
var failures:=0
var movie:=false
var flare_lit:=false
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	mode=OS.get_cmdline_user_args()[0]
	call_deferred("begin")

func check(ok:bool,label:String):
	if not ok:
		push_error(label)
		failures+=1

func begin():
	table=load("res://main.tscn").instantiate()
	table.save_path="user://test_save.json"
	table.skip_menu=true
	root.add_child(table)
	table.menus.outside_ok=false
	table.mic.allowed=false
	table.menus.camera_filter=2
	table.menus.flashes_ok=mode!="reduced"
	table.tut=-1
	table.phase="shop"
	table._gen_shop()
	table.say("Look what I found!","happy")
	table.bubble_lbl.visible_characters=-1
	table.refresh()
	for i in 36:
		if table.sfx.tracks.has("shop"):break
		OS.delay_msec(12)
		await process_frame
	table._pick_music()
	snapshot=[table.shop.duplicate(true),table.coins,table.round_n,table.score,table.cur.duplicate(),table.held.duplicate()]
	await RenderingServer.frame_post_draw
	table.dive_armed=true
	table._dive_shop(2.6)
	for i in 6:await process_frame
	room=table.dive_room
	if not is_instance_valid(room) or not "take" in room:
		print("M032 launch failure")
		quit(2)
		return
	room.unfocused=false
	room.sequence.suspended=false
	room.set_process(false)
	print("M032 ready ",mode," start frame ",Engine.get_frames_drawn())
	if mode=="movie":
		movie=true
		return
	if mode=="skip":
		await keys()
		await close()
		return
	var times:=[3.,15.,18.6,22.,32.7,55.,68.32,73.8,77.,83.4,86.52,109.6,114.,119.24,119.85,120.38,120.72,122.,125.9,128.,132.]
	var time:=0.
	for i in times.size():
		while time<times[i]-.0001:
			var dt:=minf(1./24.,times[i]-time)
			frame(dt)
			time+=dt
		if i>=17:print("at ",time," scene ",room.scene," room ",room.t," elapsed ",room.elapsed," active ",room.submerged," rest ",room.resting," focus ",room.unfocused," held ",room.sequence.held," settling ",room.settling)
		if i in [0,1,3,7,9,14,18,19]:await keys(false)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(DIR+mode+str(i)+".jpg",.94)
	check(room.scene=="Dive" and room.submerged>3.,"automatic water entry")
	await close()

func _process(dt):
	if movie:
		frame(dt)
		if room.scene=="Dive":
			if room.submerged>1.:room.autopilot=Vector3(0,0,-1)
			if room.submerged>3.1 and not flare_lit:
				key(KEY_F)
				flare_lit=true
			if room.submerged>10.:
				check(room.reached>1. and room.flares_left<12,"movie movement and flare")
				print("M032 end frame ",Engine.get_frames_drawn()," distance ",room.reached)
				movie=false
				close()
	return false

func frame(dt:float):
	if room.unfocused:
		room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.sequence._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick=Time.get_ticks_msec()
	room._process(dt)

func key(code:int):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func keys(skip:=true):
	var before:float=room.t
	var pose:Transform3D=room.view.get_camera_3d().global_transform
	key(KEY_ESCAPE)
	frame(.1)
	key(KEY_ENTER)
	frame(.1)
	check(room.sequence.held and room.t==before and room.exiting<0 and room.view.get_camera_3d().global_transform==pose,"pause / Enter at "+str(before))
	if skip:
		room.sequence.skip()
		frame(.05)
		check(room.scene=="Dive" and not room.settling and room.controls_at<=room.t,"skip into control")
		room.autopilot=Vector3.FORWARD
		for i in 84:frame(.04)
		check(room.reached>.5,"swim after skip")
	else:
		key(KEY_ESCAPE)
		frame(.016)
		check(not room.sequence.held,"resume")
	await process_frame

func close():
	key(KEY_ESCAPE)
	frame(.01)
	room.sequence.finish("leave")
	room.set_process(true)
	# Leaving plays 1.5 s of static first; give slower frames room (same as dive_test).
	for i in 400:
		if not is_instance_valid(room):break
		await process_frame
	check(not is_instance_valid(room) and not table.mic.live,"return")
	check(table.phase=="shop" and snapshot==[table.shop,table.coins,table.round_n,table.score,table.cur,table.held],"shop restoration")
	print("M032 failures ",failures)
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(1 if failures else 0)
