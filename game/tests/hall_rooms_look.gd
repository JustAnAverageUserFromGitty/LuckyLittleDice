extends SceneTree
## Stills of a room from given places: -s tests/hall_rooms_look.gd -- ID "x,y,z,yaw,pitch" ...
var m
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var room=load("res://scripts/rooms/room.gd")
	room.leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	var a:=OS.get_cmdline_user_args()
	m.fears.open_room(a[0],true)
	var r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	r.controls_at=9999.
	for i in range(1,a.size()):
		var p:=a[i].split_floats(",")
		r.cam.position=Vector3(p[0],p[1],p[2])
		r.cam.rotation=Vector3(p[4],p[3],0)
		for k in 6:
			await process_frame
		r.fear_card.hide()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://look_%d.png"%i)
	quit()
