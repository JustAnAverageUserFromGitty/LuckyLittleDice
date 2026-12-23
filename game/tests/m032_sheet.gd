extends SceneTree
## Render the M032 take at chosen moments (seconds of take time), disposable profile only.
## Usage: godot --path game -s tests/m032_sheet.gd -- PREFIX t1 t2 ...  (full-resolution PNGs)
const DIR="res://../.wipe-check/m032/"
var room
var table
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	var args:=OS.get_cmdline_user_args()
	var prefix:String=args[0]
	table=load("res://main.tscn").instantiate()
	table.save_path="user://test_save.json"
	table.skip_menu=true
	root.add_child(table)
	table.menus.outside_ok=false
	table.mic.allowed=false
	table.menus.camera_filter=int(OS.get_environment("FILTER")) if OS.get_environment("FILTER")!="" else 0
	table.tut=-1
	table.phase="shop"
	table._gen_shop()
	table.refresh()
	await process_frame
	table.dive_armed=true
	table._dive_shop(2.6)
	for i in 600:                              # the room is prepared out of sight first
		if is_instance_valid(table.dive_room) and table.dive_room.room_started:break
		await process_frame
	room=table.dive_room
	if not is_instance_valid(room) or not "take" in room:
		print("M032 launch failure")
		quit(2)
		return
	room.unfocused=false
	room.sequence.suspended=false
	room.set_process(false)
	var time:=0.
	for a in args.slice(1):
		var at:=float(a)
		while time<at-.0001:
			# Long before the first picture the steps may be longer: only what has settled by then counts.
			var dt:=minf(1./12. if time<float(args[1])-4. else 1./30.,at-time)
			frame(dt)
			time+=dt
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var name:=prefix+"_"+("%06.2f"%at).replace(".","_")+".png"
		root.get_texture().get_image().save_png(DIR+name)
		print("SHOT ",name," scene ",room.scene)
	room.sequence.finish("leave")
	room.set_process(true)
	for i in 400:
		if not is_instance_valid(room):break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0)

func frame(dt:float):
	if room.unfocused:
		room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.sequence._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick=Time.get_ticks_msec()
	room._process(dt)
