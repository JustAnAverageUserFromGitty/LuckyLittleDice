extends SceneTree
## The playable demo: -s tests/demo_test.gd -- demo             the whole way: limited shop, fifteen rounds, the door, the end card, back to the menu
##                    -s tests/demo_test.gd -- demo shots x     pictures of the door and the end: user://demo.png
##                    -s tests/demo_test.gd -- demo room SCOPO shots x   the fear really opens at its round, and the table comes back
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
	if "room" in a:await room(a[a.find("room")+1])
	else:await all_the_way("shots" in a)
	quit()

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
	var d=m.demo.door
	if shots:
		await snap()
		await wait(.8)
		await snap()
	await wait(2.4)
	if shots:await snap()
	assert(m.next_button.get_global_rect().grow(6).has_point(d.hand[3]),"the hand is not on Next")
	assert(d.hand[0].visible and d.hand[1].is_visible_in_tree(),"no hand to be seen")
	assert(d.cover.get_global_rect().is_equal_approx(m.next_button.get_global_rect()))
	for k in 3:
		m.next_round()                      # the click, as the button and the keyboard send it
		assert(m.round_n==15 and m.phase=="shop" and d.pushes==k+1)
		await wait(.12)
		if shots:await snap()
		await wait(1.3)
		assert(m.bubble_lbl.text==d.LINES[k])
		if shots:await snap()
	await wait(1.6)
	assert(d.card!=null)
	if shots:await snap()
	await wait(6.2)
	if shots:await snap()
	var words:=""
	for l in d.card.find_children("*","Label",true,false):words+=l.text
	assert(words=="Demo finishes here")
	assert(d.card.find_children("*","Button",true,false).size()==2)
	if shots:sheet.save_png("user://demo.png")
	d._menu()
	await process_frame
	assert(m.menus.title.visible and m.demo.door==null and is_equal_approx(m.sfx.change_gain,1.))
	var data=JSON.parse_string(FileAccess.get_file_as_string(m.save_path))
	assert(data!=null)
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
