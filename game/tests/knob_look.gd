extends SceneTree
## His hand on the light switch of the archive (F071), eighteen moments: -- shots x   sheet user://knob.png
var m
var r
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
	m.fears.open_room("F071",true)
	r=m.meta.hall
	while not r.visible or r.t<r.controls_at+.3 or r.phase!="timer":await process_frame
	while r.t<7.5:await process_frame
	var lamp:=OmniLight3D.new()
	lamp.light_energy=.5
	lamp.omni_range=4.
	lamp.position=Vector3(-.4,.4,.1)
	r.cam.add_child(lamp)
	r.cam.position=Vector3(r.KNOB.x-.05,r.cam.position.y,1.30)
	for i in 40:
		var d:Vector3=r.KNOB-r.cam.position
		r.yaw=atan2(-d.x,-d.z)
		r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
		await process_frame
	for down in [true,false]:
		var e:=InputEventKey.new()
		e.keycode=KEY_E
		e.physical_keycode=KEY_E
		e.pressed=down
		Input.parse_input_event(e)
		await process_frame
	if r.job.is_empty():
		print("FAIL no hand goes out: ",r.offered)
		quit(1)
		return
	var began:float=r.t
	var sheet:=Image.create(400*6,300*3,false,Image.FORMAT_RGB8)
	var n:=0
	while n<18 and r.t-began<4.:
		await process_frame
		if r.t-began<.45+n*.075:continue
		await RenderingServer.frame_post_draw
		var im:Image=root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var h:=im.get_height()
		im=im.get_region(Rect2i(int(im.get_width()*.5-h*.4),int(h*.22),int(h*.8),int(h*.6)))
		im.resize(400,300)
		sheet.blit_rect(im,Rect2i(0,0,400,300),Vector2i(n%6*400,n/6*300))
		n+=1
	sheet.save_png("user://knob.png")
	print("PASS knob_look")
	quit()
