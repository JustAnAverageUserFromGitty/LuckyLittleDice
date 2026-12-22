extends SceneTree
## What comes along from a 3D room: once, quiet, only at the table, and the window gets its name back.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func check(ok:bool,what:String):
	if not ok:print("FAIL ",what)
	assert(ok,what)
func run():
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	for i in 5:await process_frame
	m.tut=-1
	m.phase="play"
	for id in preload("res://scripts/follows.gd").AFTER:
		check(ResourceLoader.exists(preload("res://scripts/follows.gd").AFTER[id][0]),"sound of "+id)
	var f=preload("res://scripts/follows.gd").new()
	m.add_child(f)
	var name_:String=root.title
	for on in [true,false]:
		m.menus.outside_ok=on
		m.menus.streamer=false
		f.come(m,"SCOPO",.5)
		m.phase="shop"
		for i in 40:await process_frame
		check(f.log_.size()==(0 if on else 1),"not while he is in the shop")
		m.phase="play"
		for i in 30:await process_frame
		check(f.log_.size()==(1 if on else 2),"comes at the table")
		check((root.title!=name_)==on,"the window's own name, and only if it may")
		for i in 110:await process_frame
		check(root.title==name_,"gets its name back")
	for i in 200:await process_frame
	check(f.log_.size()==2,"once")
	print("PASS follows")
	quit()
