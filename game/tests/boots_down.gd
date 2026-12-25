extends "res://tests/scopo_play.gd"
## He bends as low as the rooms make him (the eyes go down, his boots stay): do the soles stay on the floor?   -s tests/boots_down.gd -- ROOM
func _process(_dt:float)->bool:return false

func low(b:MeshInstance3D)->float:
	var mi:=b.bake_mesh_from_current_skeleton_pose()
	var y:=INF
	for v in mi.get_faces():y=minf(y,(b.global_transform*v).y)
	return y

func run():
	var id:String=args[0] if not args.is_empty() else "F042"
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
	while r.t<3.:await process_frame
	var boots:=[]
	for b in r.figure_below.find_children("boot*","MeshInstance3D",true,false):boots.append(b)
	check(boots.size()==2,"two boots")
	r.set_process(false)
	var stands:Vector3=r.cam.position
	var worst:=0.
	for y in [r.eye,1.3,1.1,.95,.85,.76,.65]:
		for p in [0.,-.6,-1.1]:
			for i in 30:
				r.cam.position=Vector3(stands.x,lerpf(r.cam.position.y,y,.25),stands.z)
				r.pitch=p
				r.cam.rotation.x=p
				r.figure_below.frame(r,1./60.)
				await process_frame
			var a:=low(boots[0])
			var b:=low(boots[1])
			worst=minf(worst,minf(a,b))
			print("BOOT eyes %.2f looking %.1f  soles %.3f %.3f"%[y,p,a,b])
	print("WORST %.3f"%worst)
	print("PASS boots" if worst>-.02 else "FAIL boots %.3f in the floor"%worst)
	quit()
