extends SceneTree
## Pip scratches a cheek, frame by frame: -s tests/scratch_look.gd -- shots x    Pictures: user://scratch.png (being shy) and itch.png (the itch)
## The hand is open the whole time, and its fingers really work.
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.do_roll()
	for k in 60:await process_frame
	m.touch.mouse=m.pip_rect.global_position+Vector2(200,200)
	m.touch.start(["t_rub","A","any",[["shy",3.],["content",3.]],"rub",[]],true)
	await _sheet("scratch",func():return m.touch.paws[0] if not m.touch.paws.is_empty() else null,30)
	while not m.touch.now.is_empty():await process_frame
	m.morph.itch_progress=2.
	m.morph.itch_rest=0.
	m.morph.itch_count=2
	for k in 400:
		if m.morph.itch_elapsed>=0.:break
		m.morph.itch_progress=2.
		await process_frame
	assert(m.morph.itch_elapsed>=0.,"it doesn't itch")
	var curls:={}
	await _sheet("itch",func():
		assert(not m.morph.itch_grip,"a fist")
		curls[snappedf(m.morph.itch_paw.get_meta("flex",0.),.05)]=true
		return m.morph.itch_paw,26)
	assert(curls.size()>4,"the fingers don't work")
	print("PASS scratch, fingers in ",curls.size()," places")
	quit()
func _sheet(name_:String,hand:Callable,wait:int):
	var sheet:=Image.create_empty(1800,900,false,Image.FORMAT_RGB8)
	for i in 24:
		for k in (wait if i==0 else 2):await process_frame
		assert(hand.call()!=null,"no hand")
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var z:=im.get_width()/640.
		im=im.get_region(Rect2i(int(4*z),int(16*z),int(96*z),int(72*z)))
		im.resize(300,225,Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(im,Rect2i(0,0,300,225),Vector2i(i%6*300,i/6*225))
	sheet.save_png("user://%s.png"%name_)
