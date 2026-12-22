extends SceneTree
## F9 → NEW ON THE TABLE: every button does what it says. And the real pause menu fits. -- shots
var m
func check(ok:bool,what:String):
	print(("PASS " if ok else "FAIL ")+what)
	if not ok:quit(1)
func press(words:String):
	if not m.menus.dev_panel.visible:m.menus.toggle_dev()
	for i in 3:await process_frame
	var hit:Array=m.menus.dev_panel.find_children("*","Button",true,false).filter(func(b):return b.text==words)
	check(hit.size()==1,"button "+words)
	hit[0].pressed.emit()
	for i in 3:await process_frame
func _init():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	for i in 20:await process_frame
	m.tut=-1
	m.menus.toggle_dev()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://toys.png")
	await press("5 new charms")
	check(m.charms.size()==5 and "middle" in m.charms,"five of the new charms")
	await press("+20 coins")
	check(m.coins>=20,"coins")
	await press("The sealed box")
	check(m.box.have,"the box")
	for q in [["A dare",""],["Dare: still","still"],["Dare: eyes","eyes"],["Dare: look","look"]]:
		await press(q[0])
		check(m.dares.id!="" and (q[1]=="" or m.dares.id==q[1]),"dare "+m.dares.id)
	await press("Cups (shop)")
	check(not m.cups.open,"no cups outside the shop")
	m.menus.toggle_pause()
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://pause.png")
	print("PAUSE ",m.menus.pause_panel.get_global_rect())
	check(m.menus.pause_panel.get_global_rect().end.y<=360.,"the pause menu fits")
	for b in [m.menus.ledger_btn,m.menus.tapes_btn,m.menus.archive_btn,m.menus.memory_btn]:b.show()
	m.menus._fit_pause()
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://pause_full_s.png")
	var area:Rect2=m.menus.pause_panel.get_global_rect()
	check(area.position.y>=0. and area.end.y<=360.,"and with everything in it: %s"%area)
	print("PASS all")
	quit()
