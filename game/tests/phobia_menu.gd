extends SceneTree
## Every button under PHOBIAS in F9 opens its own encounter at the very start, and leaving it records nothing.
const Registry:=preload("res://scripts/fears/registry.gd")
var m
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func key(code:Key):
	for down in [true,false]:
		var k:=InputEventKey.new()
		k.keycode=code
		k.pressed=down
		root.push_input(k,true)
func button(text:String)->Button:
	for b in m.find_children("*","Button",true,false):
		if b.text==text and b.is_visible_in_tree():return b
	check(false,"button "+text)
	return null
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	load("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.mic.asked=false
	var book:=JSON.stringify(m.fears.book())
	for row in Registry.PHOBIAS:
		var who:String=row[1]
		key(KEY_F9)
		for i in 4:await process_frame
		if row==Registry.PHOBIAS[0]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://phobias.png")
		var b:=button("%s\n%s"%[who,row[2].to_lower()])
		var up:Node=b                                            # the last ones are a turn of the wheel further down
		while up and not up is ScrollContainer:up=up.get_parent()
		if up:up.ensure_control_visible(b)
		for i in 2:await process_frame
		var area:=b.get_global_rect()
		check(Rect2(0,0,640,360).encloses(area),who+" can be brought on screen: %s"%area)
		b.pressed.emit()
		if row[0]=="MARCO":
			check(m.menus.mic_panel.visible,"asks about the microphone first")
			button("No, use the M key").pressed.emit()
		await create_timer(1.2).timeout
		check(not m.menus.dev_panel.visible,who+" closes the panel")
		var dive:bool=row[0]=="M008"
		var room=m.dive_room if dive else m.meta.hall
		check(is_instance_valid(room),who+" opens")
		check(dive or m.fears.room_id==row[0],who+" is the right room")
		var ready_by:=Time.get_ticks_msec()+30000          # it is made in pieces, behind the black
		while dive and room.scene=="" and Time.get_ticks_msec()<ready_by:await process_frame
		check(not dive or (room.entry=="Shop" and room.scene in ["Shop","Opening"] and room.elapsed<4.),"the dive starts at its beginning: %s"%(room.scene+" %.1f"%room.elapsed if dive else ""))
		var name:Array=room._title()
		check(name.size()==2 and name[0].to_lower()==who.to_lower(),"the label matches the title: %s %s"%[who,name])
		check(name[1]==row[2],"and says what it is the fear of, in the same words: %s, %s"%[row[2],name[1]])
		m.menus.play_phobia("F095")
		check((m.dive_room if dive else m.meta.hall)==room,"a second one can't open on top")
		var made:=Time.get_ticks_msec()+60000          # a big street takes its time on a slow computer
		while not dive and not room.visible and Time.get_ticks_msec()<made:await process_frame
		for i in 60:
			if (room.sequence.held if dive else room.room_paused):break
			if i%20==0:key(KEY_ESCAPE)
			await process_frame
		check(room.sequence.held if dive else room.room_paused,who+" pauses")
		if dive:button("Leave encounter").pressed.emit()      # the boat has its own pause page
		else:key(KEY_L)
		var left:=Time.get_ticks_msec()+20000
		while is_instance_valid(room) and Time.get_ticks_msec()<left:await process_frame
		check(not is_instance_valid(room),who+" can be left")
		for i in 10:await process_frame
		check(JSON.stringify(m.fears.book())==book and m.fears.room_id=="",who+" records nothing")
		print("ok ",who)
	print("PASS phobia buttons")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
