extends "res://tests/scopo_play.gd"
## Every mask in the hospital from four sides, close: -s tests/masks_look.gd -- shots x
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
	lamp.omni_range=3.
	lamp.light_energy=1.2
	var i:=0
	for s in r.staff:
		if not s.o.has("mask"):continue
		s.p.show()
		for k in 4:
			var h:Vector3=s.p.head()
			var a:float=TAU*k/4.+.5+s.p.rotation.y
			r.cam.global_position=h+Vector3(sin(a),.25,cos(a))*.42
			r.cam.look_at(h)
			lamp.global_position=r.cam.global_position+Vector3(0,.4,0)
			await process_frame
			await process_frame
			await shot("mask%d_%d"%[i,k])
		i+=1
	print("PASS masks ",i)
	quit()
