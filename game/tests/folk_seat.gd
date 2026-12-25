extends "res://tests/scopo_play.gd"
## Everybody in the street (SCOPO) who sits: on a blanket, a bench, a swing, a seesaw. Does the cloth lie on them, and do they touch what they sit on?
##   -s tests/folk_seat.gd -- eat,swing shots      user://scopo_NN_<kind>_<who>_<n>_<side>.jpg     without kinds: all of them
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("SCOPO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	r.title_out=-9.
	r.lid.position.y=2000.
	var eye_:=Camera3D.new()
	eye_.fov=46.
	eye_.near=.02
	r.view.add_child(eye_)
	eye_.make_current()
	var kinds:PackedStringArray=args[0].split(",") if args.size() and args[0]!="shots" else PackedStringArray(["eat","sit","swing","seesaw"])
	for i in 12:await process_frame
	var n:=0
	for f in r.town.folk:
		if f.kind in kinds:f.frame(1./60.,f.p.global_position+Vector3(0,1.5,3.),true)
	for f in r.town.folk:
		if not f.kind in kinds:continue
		var sk:Skeleton3D=f.p.bones
		# The room stands still and only this one goes on, as if he stood next to them.
		m.set_process(false)
		m.meta.set_process(false)
		r.set_process(false)
		for i in 90:
			f.frame(1./60.,f.p.global_position+Vector3(0,1.5,3.),true)
			if i%6==0:await process_frame
		for k in 2:
			var c:Vector3=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("pelvis")).origin
			var to:Vector3=sk.global_basis.z.normalized()
			eye_.global_position=c+to.rotated(Vector3.UP,[.55,-1.05][k])*1.35+Vector3(0,.55,0)
			eye_.look_at(c+to*.15+Vector3(0,-.02,0))
			eye_.make_current()
			for i in 2:await process_frame
			await shot("%s_%s_%d_%d"%[f.kind,f.p.look.get("who",""),n,k])
		n+=1
	check(n>0,"somebody sits there")
	print("PASS folk_seat ",n)
	quit()
