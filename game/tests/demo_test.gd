extends SceneTree
## The playable demo: -s tests/demo_test.gd -- demo             the whole way: limited shop, fifteen rounds, the door, the end card, back to the menu
##                    -s tests/demo_test.gd -- demo shots x     pictures of the door and the end: user://demo.png
##                    -s tests/demo_test.gd -- demo room SCOPO shots x   the fear really opens at its round, and the table comes back
##                    -s tests/demo_test.gd -- demo back [shots x]   a finished file: the bad friend, then only that file is new again
##                    -s tests/demo_test.gd -- demo asleep      the only die left to roll is asleep: ROLL says so and costs nothing, a click wakes it
##                    -s tests/demo_test.gd                     without the demo nothing is different
var m
var sheet:=Image.create_empty(1280,1080,false,Image.FORMAT_RGB8)
var n:=0
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var a:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	if not "demo" in a:
		assert(m.demo==null)
		assert(m.menus.title.find_children("*","Button",true,false).any(func(b):return b.text=="Story Tour")==OS.is_debug_build())
		m.round_n=15
		m.start_round()
		assert(m.target==m.R.target(15,m.runs))
		m.phase="shop"
		m.next_round()
		assert(m.round_n==16)
		print("PASS the full game is untouched")
		quit()
		return
	assert(m.demo!=null)
	if "back" in a:await back("shots" in a)
	elif "asleep" in a:await asleep()
	elif "room" in a:await room(a[a.find("room")+1])
	else:await all_the_way("shots" in a)
	quit()

func asleep():
	m.start_round()
	while m.busy or m.scene():await process_frame
	m.do_roll()
	while m.busy or m.anim_lock:await process_frame
	await wait(3.)
	for i in 5:m.held[i]=i!=3
	m.sleepy[3]=true
	var before:=[m.rolls,m.hz.use.duplicate(),m.hz.answers.demo_rolls,m.cur.duplicate()]
	m.do_roll()
	await wait(4.)
	assert(m.bubble_lbl.text.contains("asleep"),m.bubble_lbl.text)
	assert(before==[m.rolls,m.hz.use,m.hz.answers.demo_rolls,m.cur])
	print("SAYS ",m.bubble_lbl.text)
	m.hold(3)
	assert(not m.sleepy[3] and not m.held[3])
	m.do_roll()
	assert(m.rolls==before[0]-1)
	while m.busy or m.anim_lock:await process_frame
	m.held.fill(true)
	m.do_roll()
	await wait(4.)
	assert(m.bubble_lbl.text.contains("kept everyone"),m.bubble_lbl.text)
	print("PASS asleep")

func snap():
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(426,240,Image.INTERPOLATE_LANCZOS)
	if n<12:sheet.blit_rect(im,Rect2i(0,0,426,240),Vector2i(n%3*427,n/3*241))
	n+=1

func wait(s:float):
	for k in int(s*30.):await process_frame

func all_the_way(shots:bool):
	var seen:={}
	var last:=0
	m.hz.answers["demo_rooms"]=["SCOPO","TRYPANO"]
	for r in range(1,16):
		assert(m.round_n==r and m.target==m.demo.goal(r) and m.target>last)
		last=m.target
		m.phase="shop"
		for k in 6:
			m._gen_shop()
			for it in m.shop:
				seen[it.k+" "+it.id]=true
				match it.k:
					"c":assert(it.id in m.demo.CHARMS)
					"f":assert(it.id in m.demo.FACES)
					"i":assert(it.id in m.demo.ITEMS)
					_:assert(it.k in ["n","r"],str(it))
		assert(is_instance_valid(m.demo.door)==(r==15))
		if r<15:
			m.next_round()
			assert(m.phase=="play")
	assert(not m.fears.campaign_entry("F001","workshop"))
	m.anim_lock=false
	m.refresh()
	# The archive (Messages, tapes, the Maker's log) is part of the full game
	m.hz.meta.append("devlog")
	m.hz.answers["seat_count"]=3
	m.tapes.unlock("019",true)
	m.meta.open_chat()
	m.meta.open_console("pip.exe",[])
	m.meta.fake_message()
	assert(m.tapes.found().is_empty() and m.meta.archive==null and m.meta.toast==null)
	m.menus.toggle_pause()
	assert(m.menus.pause_panel.visible and not m.menus.archive_btn.visible and not m.menus.tapes_btn.visible,"the archive is in the demo")
	m.menus.toggle_pause()
	m.hz.meta.erase("devlog")
	var d=m.demo.door
	m.hz.answers["demo_rolls"]=212
	if shots:await snap()
	assert(m.next_button.is_visible_in_tree() and not m.next_button.disabled and m.stage.scale==Vector2.ONE,"the last shop gives it away")
	await wait(1.)
	m.next_round()                          # the click, as the button and the keyboard send it
	assert(m.round_n==15 and m.phase=="shop" and d.pressed_at>=0. and d.cover.visible and m.sfx.change_gain==0.)
	m.next_round()
	await wait(2.)
	# The pause menu is there all the way through
	m.menus.toggle_pause()
	for k in 3:await process_frame
	assert(m.menus.pause_panel.visible and not d.visible,"no way out %s %s"%[m.menus.pause_panel.visible,d.visible])
	if shots:await snap()
	m.menus.toggle_pause()
	for k in 3:await process_frame
	assert(d.visible and not paused)
	var heard:=[]
	var pics:=0
	var k:=0
	while d.card==null and k<1500:
		await process_frame
		k+=1
		if d.pips.words.text!="" and d.pips.typed>=0. and d.pips.words.visible_characters==-1 and not d.pips.words.text in heard:
			heard.append(d.pips.words.text)
			var b:Rect2=d.pips.box
			assert(Rect2(0,0,640,360).encloses(b),"off the screen: "+str(b))
			assert(d.pips.words.get_minimum_size().y<=b.size.y,"too small a bubble %s %s"%[d.pips.words.get_minimum_size(),b.size])
			if shots:await snap()
	print("quiet for %.1f s"%(k/30.),heard)
	assert(heard==d.lines().map(func(l):return l[0]) and "212" in heard[1])
	assert(d.card!=null and m.hz.answers.has("demo_over"))
	await wait(1.)
	var seen_words:=func():
		var o:=[]
		for l in d.card.find_children("*","Label",true,false):o.append(l.text)
		return o
	assert(seen_words.call()==[] )
	await wait(5.)
	assert(seen_words.call()==["Demo finishes here"])
	assert(d.card.find_children("*","Button",true,false).size()==2)
	if shots:await snap()
	await wait(9.)
	assert(seen_words.call()==["Demo finishes here","I don't."])
	if shots:
		await snap()
		sheet.save_png("user://demo.png")
	d._menu()
	await process_frame
	assert(m.menus.title.visible and m.demo.door==null and is_equal_approx(m.sfx.change_gain,1.) and m.stage.scale==Vector2.ONE and not m.busy)
	var data=JSON.parse_string(FileAccess.get_file_as_string(m.save_path))
	assert(data!=null and data.horror.answers.has("demo_over"))
	print("PASS demo: ",seen.size()," different things in 90 shops, stops at 15")

func room(id:String):
	for r in m.demo.ROOMS:
		if m.demo.ROOMS[r][0]==id:m.round_n=r
	m.start_round()
	await wait(2.)
	assert(not is_instance_valid(m.meta.hall),"it doesn't wait for his dice")
	m.do_roll()
	var k:=0
	while not is_instance_valid(m.meta.hall) and k<900:
		await process_frame
		k+=1
	assert(is_instance_valid(m.meta.hall),"never opened")
	print("opened after ",k/30.," s")
	for j in 5:
		await wait(1.2)
		await snap()
	assert(m.hz.answers.demo_rooms==[id])
	m.meta.hall.done.emit("completed")
	await wait(1.)
	sheet.save_png("user://demo.png")
	print("PASS room ",id)

func put(k:int,answers:Dictionary):
	m.SaveFile.write(m.menus.file_path(k),{"runs":3,"timeline":3,"best":15,"tut":-1,"seen_shop":true,"left_midrun":false,"in_run":true,"horror":{"answers":answers},"ctx":{"round":15,"score":0,"target":0,"hands":0,"phase":"shop","last":""}})

func back(shots:bool):
	for k in 3:m.SaveFile.erase(m.menus.file_path(k+1))
	put(1,{"demo_over":true,"demo_guide":["done"],"demo_rooms":["SCOPO"]})
	put(2,{"demo_guide":["done"]})
	assert(not m.menus.title.find_children("*","Button",true,false).any(func(b):return b.text=="Story Tour"),"the Story Tour is in the demo")
	var other:=FileAccess.get_file_as_string(m.menus.file_path(2))
	m.menus.show_title()
	for once in 2:
		m.menus._pick_file(1)
		await wait(.5)
		assert(m.meta.speaking,"Pip says nothing")
		if once==0:                         # leaving in the middle of it changes nothing
			m.quit_to_menu()
			await wait(2.)
			assert(not m.meta.speaking and m.SaveFile.read(m.menus.file_path(1)).horror.answers.has("demo_over"),"gone before Pip was done")
			await wait(1.)
	var heard:=[]
	var k:=0
	while m.meta.speaking and k<2400:
		await process_frame
		k+=1
		if not m.meta.speech_line in heard and m.meta.speech_line.length()<90:
			heard.append(m.meta.speech_line)
			if shots:await snap()
		if k%20==0:m.meta.press()
	print("took %.1f s "%(k/30.),heard)
	assert("You're a bad friend." in heard)
	if shots:await snap()
	await wait(2.)
	if shots:
		await snap()
		sheet.save_png("user://demo.png")
	assert(m.menus.title.visible and not FileAccess.file_exists(m.menus.file_path(1)) and m.menus.file_btns[0].text.contains("New File"))
	assert(FileAccess.get_file_as_string(m.menus.file_path(2))==other,"another file was touched")
	m.menus._pick_file(1)
	await wait(1.)
	assert(m.round_n==1 and m.played_runs()<=1 and not m.demo.finished() and not m.meta.speaking and m.demo.guide.learnt()==[] and m.demo.seen()==[])
	print("PASS a bad friend, and a new file: ",m.bubble_lbl.text)
