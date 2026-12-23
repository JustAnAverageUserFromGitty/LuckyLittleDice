extends SceneTree
## The deaths by hand: -s tests/killed_test.gd -- WHO [shots x]. Without a number: a dead friend can't be bought back.
var m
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
	m.pip_detail=2
	if a.is_empty():
		var h=m.hz
		h.fade=[3,1,0,0,0]
		h.steps=4
		h.ledger=[{"t":"Bo","run":1,"back":false,"f":0},{"t":"Bo's voice","run":2,"back":false,"f":0},{"t":"Tilly's voice","run":3,"back":false,"f":1},{"t":"Bo's face","run":4,"back":false,"f":0}]
		h.meta.append("died_0")
		assert(h.killed(0) and not h.killed(1))
		assert(h.latest_lost()=="Tilly's voice")
		assert(h.return_one()=="Tilly's voice" and h.fade[1]==0)
		assert(h.latest_lost()=="" and h.return_one()=="" and h.fade[0]==3)
		m.friends.after_rebuild()
		print("PASS killed: stays dead, the others can still be brought back")
		quit()
		return
	if a[0]=="leave":                       # the pause menu, and out of it to the title, in the middle of a death
		for k in 40:await process_frame
		m.friends.die(1)
		for k in 420:await process_frame
		assert(m.sfx.change_gain<1. and m.friends.end.visible)
		m.menus.toggle_pause()
		for k in 5:await process_frame
		var was:float=m.friends.end.t
		assert(m.menus.pause_panel.visible and not m.friends.end.visible,"the menu is under it")
		for k in 60:await process_frame
		assert(m.friends.end.t==was,"it goes on behind the menu")
		m.quit_to_menu()
		for k in 5:await process_frame
		assert(m.menus.title.visible and not is_instance_valid(m.friends.end) and not m.friends.busy and is_equal_approx(m.sfx.change_gain,1.))
		m.start_file("user://test_save.json")
		for k in 30:await process_frame
		assert(m.friends.died(1),"forgotten")
		print("PASS leaving in the middle of it")
		quit()
		return
	var i:=int(a[0])
	m.hz.fade[i]=3
	for k in 40:await process_frame
	m.friends.die(i)
	assert(m.friends.busy)
	var sheet:=Image.create_empty(320*5,180*8,false,Image.FORMAT_RGB8)
	var lines:={}
	var k:=0
	var n:=0
	var every:=int(a[3]) if a.size()>3 else 20
	while m.friends.busy and k<1500:
		await process_frame
		if m.bubble_lbl.text!="":lines[m.bubble_lbl.text]=true
		if a.has("shots") and k%every==0 and n<40:
			m.pip_detail=2
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var s:=im.get_width()/640.
			im=im.get_region(Rect2i(0,int(20*s),int(440*s),int(247*s)))
			im.resize(320,180,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(im,Rect2i(0,0,320,180),Vector2i(n%5*320,n/5*180))
			n+=1
		k+=1
	if a.has("shots"):sheet.save_png("user://killed.png")
	print("SAID ",lines.keys()," in ",k/30," s")
	assert(not m.friends.busy and m.friends.died(i) and m.hz.killed(i))
	assert(get_nodes_in_group("x").is_empty())
	assert(is_instance_valid(m.friends.bodies[i]) and m.friends.bodies[i].is_visible_in_tree(),"nothing is left lying there")      # straight away, not at the next rebuild
	var still:Transform2D=m.friends.bodies[i].get_global_transform()
	for q in 90:await process_frame
	assert(m.friends.bodies[i].get_global_transform()==still,"a dead friend moved")
	if a.has("shots"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://after.png")
	print("PASS killed ",i)
	quit()
