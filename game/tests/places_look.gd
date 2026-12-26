extends SceneTree
## What a place looks like when he comes in, and how large it is: -s tests/places_look.gd -- ID [ID ...]. Four ways from where he starts.
var m
func _init():
	preload("res://scripts/rooms/fright.gd").off=true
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
	m.fears.open_room(OS.get_cmdline_user_args()[0],true)
	for i in 1200:
		await process_frame
		if m.meta.hall!=null and m.meta.hall.visible and m.meta.hall.t>2.5:break
	var r=m.meta.hall
	if r==null:
		print("FAIL opens another way")
		quit()
		return
	print("SIZE ",r.bounds.size if "bounds" in r else "?"," at ",r.cam.global_position)
	var yaw:float=r.yaw if "yaw" in r else r.cam.rotation.y
	for i in 4:
		for k in 6:
			if "yaw" in r:r.yaw=yaw+i*TAU/4.
			r.cam.rotation=Vector3(-.12,yaw+i*TAU/4.,0)
			await process_frame
		if "fear_card" in r and r.fear_card:r.fear_card.hide()
		r.cam.rotation=Vector3(-.12,yaw+i*TAU/4.,0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://place_%d.png"%i)
	print("PASS place")
	quit()
