extends SceneTree
## Render the ending on the boat (M008, cinema/morning.gd) at chosen seconds. Disposable profile only.
## Usage: godot --path game -s tests/ending_sheet.gd -- PREFIX t1 t2 ...   FILTER=0..2 picks the tape.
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
	table=load("res://main.tscn").instantiate()
	table.save_path="user://test_save.json"
	table.skip_menu=true
	root.add_child(table)
	table.menus.outside_ok=false
	table.mic.allowed=false
	table.menus.camera_filter=int(OS.get_environment("FILTER")) if OS.get_environment("FILTER")!="" else 0
	table.tut=-1
	await process_frame
	table.open_dive("Ending")
	for i in 900:
		if is_instance_valid(table.dive_room) and table.dive_room.room_started:break
		await process_frame
	room=table.dive_room
	room.set_process(false)
	for a in args.slice(1):
		while room.elapsed<float(a)-.0001 and room.exiting<0:
			room.unfocused=false
			room.last_tick=Time.get_ticks_msec()
			room._process(minf(1./30.,float(a)-room.elapsed))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(DIR+args[0]+"_"+("%06.2f"%float(a)).replace(".","_")+".png")
	var ok:bool=room.scene=="Ending" and room.morning!=null
	print("PASS the ending was drawn" if ok else "FAIL no ending")
	room.leave(false)
	room.set_process(true)
	for i in 400:
		if not is_instance_valid(room):break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0 if ok else 1)
