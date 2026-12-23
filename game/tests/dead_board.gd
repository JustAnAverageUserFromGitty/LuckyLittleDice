extends SceneTree
## What a death leaves on the table: -s tests/dead_board.gd -- [shots x]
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
	m.menus.outside_ok=false
	m.tut=-1
	for i in 5:
		m.hz.fade[i]=3
		m.hz.meta.append("died_%d"%i)
	m._rebuild_faces()
	m.refresh()
	for i in 5:assert(is_instance_valid(m.friends.bodies[i]) and m.friend_icons[i].modulate.a==0.,"no body for %d"%i)
	for n in 3:
		if n==1:m.cur=[5,4,3,2,1]
		if n==1:m.refresh()
		for k in 40:await process_frame
		if OS.get_cmdline_user_args().has("shots"):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://board%d.png"%n)
	print("PASS board")
	quit()
