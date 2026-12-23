extends SceneTree
## From Pip's line to the first steps in the 3D room, the way the demo does it, as one sheet of pictures: -s tests/way_in_film.gd -- demo SCOPO shots x [seconds between pictures]   user://film.png
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	var a:=OS.get_cmdline_user_args()
	var gap:=float(a[4]) if a.size()>4 else .4
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	for r in m.demo.ROOMS:
		if m.demo.ROOMS[r][0]==a[1]:m.round_n=r
	m.start_round()
	var k:=0
	while not (is_instance_valid(m.demo.made) and m.demo.made.made_ready) and k<6000:
		await process_frame
		k+=1
	print("ready after ",k)
	for i in 30:await process_frame
	m.do_roll()
	while not m.demo.leading:await process_frame
	var sheet:=Image.create_empty(2400,1350,false,Image.FORMAT_RGB8)
	for i in 25:
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.resize(478,268,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(im,Rect2i(0,0,478,268),Vector2i(i%5*480,i/5*270))
		for f in int(gap*30.):await process_frame
	sheet.save_png("user://film.png")
	print("PASS film")
	quit()
