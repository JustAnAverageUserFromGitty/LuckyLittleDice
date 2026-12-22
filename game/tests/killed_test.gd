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
	print("PASS killed ",i)
	quit()
