extends "res://tests/scopo_play.gd"
## Those in the hospital who show the way, from where he stands and from beside them: -s tests/point_look.gd -- shots x
func _process(_dt:float)->bool:return false
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("TRYPANO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.:await process_frame
	r.set_process(false)
	r.lid.hide()
	for q in r.get_children():
		if q is ColorRect or q is TextureRect and q.texture is GradientTexture2D or q is Label:q.hide()
	r.fear_card.hide()
	var lamp:=OmniLight3D.new()
	r.view.add_child(lamp)
	lamp.omni_range=6.
	lamp.light_energy=1.5
	var all:Array=r.wing.people.filter(func(s):return s.to!=Vector3.ZERO)
	all.append(r._doctor())
	all.append(r.wing.rows[0])
	for i in all.size():
		var s=all[i]
		s.p.show()
		var ahead:Vector3=s.p.global_basis.z
		var beside:Vector3=s.p.global_basis.x
		var him:Vector3=s.p.global_position+ahead*1.7+Vector3(0,1.56,0)
		s.halted=true
		s.p.watch=him
		s.show=s.to if s.to!=Vector3.ZERO else (Vector3(31.,1.2,-38.9) if i==all.size()-2 else r.wing.OUT+Vector3(0,1.25,0))
		for k in 75:s.frame(1./30.,him)
		var hand:Vector3=s.p.bones.global_transform*s.p.bones.get_bone_global_pose(s.p._id["hand_l" if s.point_side>0 else "hand_r"]).origin
		var views:=[[him,s.p.global_position+Vector3(0,1.15,0)],[s.p.global_position+(ahead*1.15+beside*.55*s.point_side)+Vector3(0,1.6,0),s.p.global_position+Vector3(0,1.2,0)],[hand+(him-hand).normalized()*.42,hand]]
		for k in views.size():
			r.cam.global_position=views[k][0]
			r.cam.look_at(views[k][1])
			lamp.global_position=r.cam.global_position+Vector3(0,.5,0)
			await process_frame
			await process_frame
			await shot("p%d_%d"%[i,k])
	print("PASS point ",all.size())
	quit()
