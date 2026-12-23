extends "res://tests/room_speed.gd"
## The same places of a room as pictures, to hold an old version against a new one. -s tests/room_pics.gd -- ID FOLDER shots x
## The folder is made in user://. Time stands still at each place, so only what is drawn can differ.
func run():
	var a:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	seed(5)
	var g=load("res://scripts/core/graphics.gd")
	if "adapt" in g:g.adapt=false
	m.fears.open_room(a[0],true)
	r=m.meta.hall
	while not r.visible:await process_frame
	DirAccess.make_dir_recursive_absolute("user://"+a[1])
	var spots:Array=SPOTS[a[0]] if not SPOTS[a[0]].is_empty() else r.SPOTS
	for s in spots:
		if r.has_method("speed_spot"):r.speed_spot({"at":s[1],"to":s[2],"stage":s[3]})
		await create_timer(.7).timeout
		r.view.get_texture().get_image().save_png("user://%s/%s_%s.png"%[a[1],a[0],s[0]])
	print("PASS room pics")
	quit()
