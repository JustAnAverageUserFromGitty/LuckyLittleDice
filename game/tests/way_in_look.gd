extends SceneTree
## What the table does on the way into a room, as pictures.  -s tests/way_in_look.gd -- F094 shots x [gentle]     or, one after another:  -- F094 F051 film shots x
var m
var r
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	for i in 4:await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cur=[3,2,1,4,0]
	m.held=[false,true,false,false,true]
	m.refresh()
	for i in 30:await process_frame
	m.fears.taste().set_limit("motion","gentle" if args.has("gentle") else "standard")
	if args.has("film"):
		await create_timer(1.).timeout
		for id in args:
			if id in ["film","shots","x","M008"]:continue
			assert(m.fears.open_room(id,true))
			r=m.meta.hall
			while not r.visible:await process_frame
			while r.t<1.6:await process_frame
			r.leave("cancelled")
			while is_instance_valid(r) and not r.is_queued_for_deletion() and not r.closed:await process_frame
			await create_timer(1.2).timeout
		m.open_dive("Shop",true)
		await create_timer(12.).timeout
		print("PASS ways film")
		quit()
		return
	if args[0]=="M008":
		m.open_dive("Opening" if args.has("late") else "Shop",true)
		for i in 400:
			await process_frame
			if is_instance_valid(m.dive_room) and m.dive_room.take!=null and m.dive_room.take.flood!=null:break
		var d=m.dive_room
		for i in 9:
			while d.sequence.time<.5+i*.82:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://w_%02d.jpg"%i,.9)
		assert(not d.snapshot.visible or d.sequence.time<7.45)
		print("PASS way in M008")
		quit()
		return
	assert(m.fears.open_room(args[0],true))
	r=m.meta.hall
	while not r.visible:await process_frame
	assert(is_instance_valid(r.from_table))
	print("PIPS ",r.from_table.pips.size()," DICE ",r.from_table.dice.size()," side ",r.from_table.side," talk ",r.from_table.talk," board ",r.from_table.board)
	var long:float=(r.from_table.LONG[r._way_in()]+r.from_table.OUT)/r.from_table.PACE+.2
	for i in 12:
		var at:float=[.80,.86,1.0,1.44,1.50,1.7,2.4,2.62,2.9,3.38,3.46,3.55][i] if args.has("close") else .3+(long-.2)*i/11.
		while is_instance_valid(r) and r.t-r.table_from<at:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://w_%02d.jpg"%i,.9)
	if not args.has("close"):assert(not is_instance_valid(r.from_table) or r.from_table.over)
	print("PASS way in ",args[0])
	quit()
