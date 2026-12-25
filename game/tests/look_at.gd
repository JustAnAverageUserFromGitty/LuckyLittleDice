extends "res://tests/scopo_play.gd"
## Any corner of any room, from anywhere, with a small lamp of its own: does it touch what it hangs from?
##   -s tests/look_at.gd -- ROOM shots x,y,z,tx,ty,tz[,seconds] …      user://scopo_NN_at_ROOM_<n>.jpg
func _process(_dt:float)->bool:return false          # what scopo_play counts is only in SCOPO

func run():
	var id:String=args[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	r.title_out=-9.
	var eye_:=Camera3D.new()
	eye_.fov=46.
	eye_.near=.02
	r.view.add_child(eye_)
	var lamp:=OmniLight3D.new()
	lamp.light_energy=.7
	lamp.omni_range=5.
	eye_.add_child(lamp)
	eye_.make_current()
	var n:=0
	for a in args.slice(2):
		var v:=Array(a.split_floats(","))
		eye_.global_position=Vector3(v[0],v[1],v[2])
		eye_.look_at(Vector3(v[3],v[4],v[5]))
		await wait(v[6] if v.size()>6 else .3)
		if r.get("veil")!=null:r.veil.modulate.a=0.
		if r.get("lid") is Control:r.lid.position.y=2000.                       # his own eyelids, SCOPO: the room shows them again every frame
		eye_.make_current()
		for i in 3:await process_frame
		await shot("at_%s_%d"%[id,n])
		n+=1
	print("PASS looked ",id)
	quit()
